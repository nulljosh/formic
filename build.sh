#!/bin/bash
# Build YouTube Ad Punisher for every browser.
#   ./build.sh zip     store zip for Chrome, Edge, Brave, Opera and Firefox
#   ./build.sh safari  Safari app, built and installed to ~/Applications
#   ./build.sh         both
# The Safari build needs only the Xcode Command Line Tools, not Xcode. It is
# ad-hoc signed unless SIGN_ID names a codesigning identity, for example
#   SIGN_ID="Apple Development: you@example.com (TEAMID)" ./build.sh safari
set -euo pipefail
cd "$(dirname "$0")"

NAME="YouTube Punisher"
EXT_FILES=(manifest.json background.js content.js popup.html popup.js icons LICENSE)
VERSION=$(plutil -extract version raw -o - manifest.json)
SIGN_ID=${SIGN_ID:--}
DIST=dist

build_zip() {
  mkdir -p "$DIST"
  local out="$DIST/youtube-punisher-$VERSION.zip"
  rm -f "$out"
  zip -qrX "$out" "${EXT_FILES[@]}" -x '*.DS_Store'
  echo "zip:    $out"
}

build_safari() {
  local sdk app appex tmp dest
  sdk=$(xcrun --sdk macosx --show-sdk-path)
  app="$DIST/$NAME.app"
  appex="$app/Contents/PlugIns/$NAME Extension.appex"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' RETURN

  rm -rf "$app"
  mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$appex/Contents/MacOS" "$appex/Contents/Resources"

  # One binary for both Mac architectures.
  local cc=(xcrun clang -O2 -fobjc-arc -isysroot "$sdk" -mmacosx-version-min=11.0 -arch arm64 -arch x86_64)
  "${cc[@]}" -fapplication-extension -Wl,-e,_NSExtensionMain -Wl,-application_extension \
    -framework Foundation safari/SafariWebExtensionHandler.m \
    -o "$appex/Contents/MacOS/YouTubePunisherExtension"
  "${cc[@]}" -framework Foundation -framework SafariServices safari/main.m \
    -o "$app/Contents/MacOS/YouTubePunisher"

  # Safari reads the web extension from the appex's Resources.
  cp -R "${EXT_FILES[@]}" "$appex/Contents/Resources/"
  cp safari/App-Info.plist "$app/Contents/Info.plist"
  cp safari/Extension-Info.plist "$appex/Contents/Info.plist"
  for plist in "$app/Contents/Info.plist" "$appex/Contents/Info.plist"; do
    plutil -replace CFBundleShortVersionString -string "$VERSION" "$plist"
    plutil -replace CFBundleVersion -string "$VERSION" "$plist"
  done

  mkdir "$tmp/AppIcon.iconset"
  cp icons/icon16.png "$tmp/AppIcon.iconset/icon_16x16.png"
  cp icons/icon32.png "$tmp/AppIcon.iconset/icon_16x16@2x.png"
  cp icons/icon32.png "$tmp/AppIcon.iconset/icon_32x32.png"
  cp icons/icon128.png "$tmp/AppIcon.iconset/icon_128x128.png"
  iconutil -c icns "$tmp/AppIcon.iconset" -o "$app/Contents/Resources/AppIcon.icns"

  # Safari requires the extension, and its app, to be sandboxed.
  codesign --force --sign "$SIGN_ID" --entitlements safari/sandbox.entitlements "$appex"
  codesign --force --sign "$SIGN_ID" --entitlements safari/sandbox.entitlements "$app"
  codesign --verify --strict "$app"

  dest="$HOME/Applications/$NAME.app"
  mkdir -p "$HOME/Applications"
  rm -rf "$dest"
  cp -R "$app" "$dest"
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R -trusted "$dest"
  pluginkit -a "$dest/Contents/PlugIns/$NAME Extension.appex"
  echo "safari: $dest"
  open "$dest" || true

  if [ "$SIGN_ID" = "-" ]; then
    cat <<'EOF'

Ad-hoc signed, so Safari hides it until unsigned extensions are allowed:
  1. Safari > Settings > Advanced > tick "Show features for web developers"
  2. Settings > Developer > tick "Allow unsigned extensions"
     (Safari clears this each time it quits)
  3. Settings > Extensions > tick "YouTube Ad Punisher"
  4. On youtube.com, click the extension's toolbar icon > Always Allow on This Website
EOF
  fi
}

case "${1:-all}" in
  zip) build_zip ;;
  safari) build_safari ;;
  all) build_zip; build_safari ;;
  *) echo "usage: $0 [zip|safari|all]" >&2; exit 1 ;;
esac
