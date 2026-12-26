# 🎯 YouTube Ad Punisher

> **Auto-reloads YouTube pages when an ad plays — preserving your playback position. Punish the ads.**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Chrome Extension](https://img.shields.io/badge/Chrome-Extension-blue.svg)](https://chrome.google.com/webstore)
[![Manifest V3](https://img.shields.io/badge/Manifest-V3-green.svg)](https://developer.chrome.com/docs/extensions/mv3/)

---

## The Problem

Ad density on YouTube is channel-dependent and changes over time — some channels front-load several ads, others run none. Traditional ad blockers can get detected by YouTube's anti-adblock system ("Ad blockers are not allowed here"), and the skip button takes a few seconds to appear. You sit there, hostage.

## The Solution

**Reload the page.** That's it. Two reloads and the ad is gone. Every time.

🎯 YouTube Ad Punisher automates this: the moment an ad appears, it captures your exact playback timestamp, reloads the page, and YouTube auto-seeks back to where you were. No ads. No waiting. No skip button hunting.

## Tips

- **Auto escape:** after 3 reloads, the extension automatically switches to a helper tab for 4 seconds (George's discovery, now automated), then switches back. No manual tab switching needed.

- **Ads keep coming after reload?** Switch to another tab for a few seconds, then switch back. Chrome throttles background tabs, which lets the ad state settle — George discovered this works every time.
- **Incognito:** see the Incognito section above.

## How It Works

```
Ad detected → Capture timestamp → Reload page → Auto-seek to timestamp → Resume
                    ↓ (if 3 reloads fail)
              Redirect to yout-ube.com (ad-free mirror, no looping)
```

### Two strategies

1. **Reload** (primary) — reloads the page 1-3 times. YouTube re-evaluates ad serving on each reload; after 1-2 cycles the ad slot is empty and the video plays clean. Timestamp is preserved via `&t=Xs` URL param + JS seek.
2. **yout-ube.com redirect** (fallback) — if reloads don't clear the ad after 3 attempts, redirects to `yout-ube.com` (an ad-free YouTube mirror). The URL includes `&loop=0` to prevent the infinite replay issue that the mirror has by default.

1. **Detect** — watches for `.ad-showing` class, skip buttons, and ad overlays (every 500ms + MutationObserver)
2. **Capture** — grabs `video.currentTime` and saves it to sessionStorage
3. **Reload** — `location.replace()` with `&t=Xs` in the URL
4. **Restore** — YouTube auto-seeks to the timestamp; playback resumes
5. **Cooldown** — 3-second guard prevents reload loops

## Features

- ✅ **Zero ads** — reloads until the ad is gone (usually 1-2 cycles)
- ✅ **Timestamp preserved** — never lose your place in the video
- ✅ **Live streams** — plain reload (no timestamp to preserve)
- ✅ **Ad history database** — every ad logged with advertiser, duration, skip text, video, and timestamp
- ✅ **Export** — JSON or CSV download of all collected ad data
- ✅ **Popup viewer** — click the extension icon to see stats, top advertisers, and full history
- ✅ **No permissions abuse** — only `storage`, only on YouTube domains

## Install

One codebase runs in Chrome, Edge, Brave, Opera, Vivaldi, Arc, Firefox (desktop and Android), Safari and Orion. `./build.sh zip` makes the store zip that works for the Chrome, Edge, Opera and Firefox stores.

### Chrome / Edge / Brave / Opera / Vivaldi / Arc
1. Clone the repo:
   ```bash
   git clone https://github.com/nulljosh/youtube-punisher.git
   ```
2. Open `chrome://extensions` (`edge://extensions` in Edge)
3. Enable **Developer mode**
4. Click **Load unpacked** → select the `youtube-punisher` folder

### Firefox
1. Open `about:debugging#/runtime/this-firefox`
2. Click **Load Temporary Add-on** → select `manifest.json`

Firefox drops temporary add-ons when it quits. To keep it, sign the zip through addons.mozilla.org.

### Safari (macOS)
Needs only the Xcode Command Line Tools (`xcode-select --install`), not Xcode:

```bash
./build.sh safari
```

This builds `YouTube Punisher.app`, installs it to `~/Applications` and opens Safari's Extensions settings. Then:

1. Settings → Extensions → tick **YouTube Ad Punisher**
2. Settings → Websites → **YouTube Ad Punisher** → set youtube.com and m.youtube.com to **Allow**

The build signs with this Mac's Apple Development certificate if it has one (Xcode → Settings → Accounts → Manage Certificates → + → Apple Development), and Safari keeps it enabled across restarts. Without one it is ad-hoc signed, and Safari only shows it after Settings → Advanced → **Show features for web developers**, then Developer → **Allow unsigned extensions**. Safari clears that setting every time it quits.

Safari 18 can also load the folder directly: Settings → Developer → **Add Temporary Extension**. Like Firefox, it lasts until Safari quits.

The older AppleScript watcher (`yt-ad-watch.sh` + `scoverlay.js`) still works without installing anything.

## The Ad History Database

Every ad YouTube serves you is recorded:

| Field | What it captures |
|---|---|
| Timestamp | When the ad was detected |
| Advertiser | Company name from the ad overlay |
| Video | Title of the video you were watching |
| Video time | Your playback position before reload |
| Ad duration | Length of the ad |
| Skip text | "Skip Ad" button text (if available) |
| Action | Reloaded or skipped |

Export as **JSON** or **CSV** from the popup. Data stays local — nothing is sent anywhere.

## Why Reloads Work (and Why Nobody Thought of This)

YouTube's ad system serves ads as part of the page load. When you reload, YouTube re-evaluates whether to serve an ad based on your session state. After 1-2 reloads, the ad slot is typically empty and the video plays directly. This is a **client-side, zero-cost** workaround — no filter lists, no network blocking, no detection by YouTube's anti-adblock system.

### The Scale Question

If millions of users did this, each reload = a full page load = server request. YouTube would see a spike in page loads but a drop in ad impressions. It's not a DDoS (no amplification, no botnet), but it's a **passive protest**: every reload is a vote that says "I will not watch your ad." The ad revenue model breaks when reloads are cheaper than ad views.

> *"Every reload is a vote: I will not watch your ad."*
> — George Anton, creator

## Comparison with Other Tools

| Tool | How it works | Reloads? | Collects data? |
|---|---|---|---|
| **uBlock Origin** | Blocks ad network requests | No | No |
| **SponsorBlock** | Skips sponsored segments in videos | No | No |
| **Enhancer for YouTube** | Auto-clicks "Skip Ad" button | No | No |
| **🎯 YouTube Ad Punisher** | Detects ad → reloads → seeks to timestamp | Yes | Yes |
| **Popup blockers** | Block `window.open()` popups | No | No |

**Best combo:** uBlock Origin (blocks most ads) + 🎯 YouTube Ad Punisher (catches the ones that slip through and logs them) + SponsorBlock (skips sponsor reads). They don't conflict.

## Limitations

- YouTube changes DOM class names periodically — if ads aren't detected, check the console for `[YT-AdReloader]` logs
- Some ads (mid-roll on live streams) can't preserve position — plain reload
- YouTube's "Premium" upsell interstitials may need a second reload cycle (handled by cooldown)

## Files

| File | Purpose |
|---|---|
| `manifest.json` | Manifest V3, valid in Chromium browsers, Firefox and Safari |
| `content.js` | Ad detection + reload + timestamp restore + history tracking |
| `popup.html` / `popup.js` | Ad history viewer with export |
| `background.js` | Background script (service worker, or event page in Firefox) |
| `build.sh` | Store zip and Safari app builds |
| `safari/` | Host app and extension wrapper for Safari |

## License

MIT — do whatever you want with it.

---

**Built with [Alice (SIFTA)](https://github.com/antonpictures/ANTON-SIFTA) for George Anton.**

*"If millions installed this, YouTube would feel every reload."* 🐜
