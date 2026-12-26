# Formic

> **The ant that stings YouTube ads.** It skips them, reloads past the ones that won't skip and past fake buffer stalls, and keeps your place in the video. One codebase for Chrome, Firefox and Safari.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Manifest V3](https://img.shields.io/badge/Manifest-V3-green.svg)](https://developer.chrome.com/docs/extensions/mv3/)
[![Browsers](https://img.shields.io/badge/Browsers-Chrome%20%7C%20Firefox%20%7C%20Safari-blue.svg)](#install)

Formic (from formic acid, an ant's sting) is a fork of George Anton's [YouTube Ad Punisher](https://github.com/antonpictures/youtube-punisher), adding Firefox and Safari support and skip-first ad handling. Site: **[formic.jaybulb.com](https://formic.jaybulb.com/)**

![QA recording in Safari: a simulated ad gets its Skip button pressed and jumps to its end, then the page reloads back to the same moment](docs/qa.gif)

*QA run in Safari 18 on a real YouTube page: a simulated ad (the `ad-showing` state plus a Skip button) is skipped and jumped to its end, then after 5 seconds the page reloads and the video carries on where it was. An "Up next" recommendation card is blacked out.*

## What it does

- **Video ads:** jumps the ad to its end and clicks **Skip**. If the ad is still there after 5 seconds, it reloads the page and puts you back at your timestamp.
- **Silent survey ads:** clicks **Skip survey**.
- **Fake buffer stalls:** when YouTube holds a cached video on a loading spinner to punish ad blockers, it reloads to get past it.
- **Fallback:** after 3 reloads it switches tabs for 4 seconds, which lets YouTube settle, then waits the ad out.
- **Local history:** logs every ad with advertiser, video, time and action. Export JSON or CSV from the toolbar popup. Nothing leaves your machine.

## Install

Download and unzip the latest [release](https://github.com/nulljosh/formic/releases), or clone the repo (the extension is in `extension/`):

```bash
git clone https://github.com/nulljosh/formic.git
```

### Chrome, Edge, Brave, Opera, Vivaldi, Arc
1. Open `chrome://extensions` (`edge://extensions` in Edge) and turn on **Developer mode**
2. **Load unpacked** → choose the unzipped folder, or `extension/` in a clone

### Firefox
1. Open `about:debugging#/runtime/this-firefox`
2. **Load Temporary Add-on** → choose `manifest.json` (in `extension/` in a clone)

Firefox removes temporary add-ons when it quits. A permanent install needs the zip signed through addons.mozilla.org.

### Safari (macOS)
Needs only the Xcode Command Line Tools (`xcode-select --install`):

```bash
./build.sh safari
```

This builds `Formic.app` into `~/Applications` and opens Safari's settings. Tick **Formic** under Extensions, then under Websites set youtube.com and m.youtube.com to **Allow**.

If the Mac has an Apple Development certificate (Xcode → Settings → Accounts → Manage Certificates), the build is signed with it and stays enabled across Safari restarts. Without one it is ad-hoc signed: turn on Settings → Advanced → **Show features for web developers**, then Developer → **Allow unsigned extensions**. Safari clears that setting every time it quits.

## Permissions

Only `storage`, plus access to YouTube (`youtube.com`, `m.youtube.com`). No background network calls.

## What's new in 1.11.0

- The fork is now **Formic**, with a [site](https://formic.jaybulb.com/). The repo moved to `nulljosh/formic` and the extension code into `extension/`.

## What's new in 1.10.0

- Runs in Firefox and Safari as well as Chromium browsers. `./build.sh zip` makes the store zip, `./build.sh safari` the Safari app.
- Skips ads by jumping them to their end, and reloads only if that fails. No more redirect to the third-party site yout-ube.com.
- Popup: Clear All asks for a second click (Firefox and Safari block `confirm()` in popups), exports download in every browser, and the CSV timestamp column is filled in.
- Includes George's 1.9.0: fake buffer stall recovery, proposed by **Saduraku** in issue #4, and survey ad skipping.

## Layout

| Folder | What's in it |
|---|---|
| `extension/` | The extension: manifest, scripts, popup, icons |
| `safari/` | Host app and wrapper for Safari |
| `docs/` | The site and the QA recording |
| `store/` | Chrome Web Store kit and promo art |
| `legacy/` | The old AppleScript helper for Safari |
| `build.sh` | `./build.sh zip`, `./build.sh safari`, or both |
| `wrangler.toml` | Deploys `docs/` to formic.jaybulb.com (`npx wrangler deploy`) |

## Tips

- **Ads keep coming after a reload?** Switch tabs for a few seconds and come back. Background tabs get throttled, which lets YouTube settle.
- **Private windows:** allow the extension there. Chrome: Details → Allow in Incognito. Firefox: Manage → Run in Private Windows. Safari: Extensions → Allow in Private Browsing.
- **Debugging:** the extension logs to the YouTube tab's console with the prefix `[YT-AdReloader]`.

## Why reloads work

YouTube serves ads as part of the page load. A reload makes YouTube re-evaluate ad serving for your session; after 1–2 cycles the ad slot is usually empty. It is a client-side, zero-cost workaround: no filter lists, no network blocking.

At scale this is a **passive protest**: every reload is a vote that says "I will not watch your ad."

> *"Every reload is a vote: I will not watch your ad."* — George Anton, creator

## Credits

- **George Anton** ([antonpictures](https://github.com/antonpictures)) created YouTube Ad Punisher with Alice (SIFTA): the reload trick, the ad history, the tab-switch escape, survey ad skipping and the ant.
- **Saduraku** proposed fake buffer stall recovery in issue #4 and shared the first version.
- **Joshua Trommel** ([nulljosh](https://github.com/nulljosh)) made Formic: skip-to-end, the Firefox and Safari port, `build.sh` and the site.
- Site footage: a Joshua Tree timelapse by the US National Park Service (public domain).

## License

MIT — see [LICENSE](LICENSE). Copyright George Anton and Alice (SIFTA) for the original, and Joshua Trommel for the fork.
