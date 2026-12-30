# Productivity Studio

[Launch Productivity Studio on Android, Linux or Windows](https://sherifalnimr.github.io/productivity-studio/)

Open in a modern browser. On Android use Chrome’s Add to Home screen menu. On Windows and Linux use the install option in Chrome or Edge if available. Wait for **Offline ready** before disconnecting.

- Draw up to 48 frames at 800 × 450, preview, save and reopen JSON projects, export PNG or animated GIF.
- Merge, extract and rotate PDF pages or add JPEG and PNG images.
- Edit plain text, print notes or save TXT, and edit simple CSV tables. Formula-like CSV values are escaped on export.
- Save your work before navigating away. The web edition has no cloud storage or autosave. Native desktop editors, macOS OCR and proprietary project import are separate from these tools.

For local development serve the docs folder over localhost with Python 3 using `python3 -m http.server 8080 --directory docs --bind 127.0.0.1`. Open http://127.0.0.1:8080/. The web edition includes pdf-lib, gifenc and Papa Parse with their licenses in docs.

## Mac edition

A local macOS launcher for creative and office workflows on Apple silicon. Includes PDF page assembly, Vision OCR to plain text and a searchable format guide.

![12-frame ball animation exported by AniCraft](tests/bounce.gif)

[Read the animation compatibility audit](ANIMATION.md) before using Adobe project files.

## Build on a Mac

Install Xcode command line tools, Python 3 and the apps you intend to use. Run `bash assemble.sh` from the repository root in a clean checkout. This copies installed apps from /Applications and downloads pdf-lib 1.17.1 from npm. Missing apps leave their launcher buttons unavailable. Keep the resulting work/stage folder together. The launcher is locally signed, with no notarization. The source repository does not distribute third-party apps or the personal disk image.

For a personal disk image, rename a copy of work/stage to Productivity Studio in an empty directory, then use Disk Utility to create an image from that directory. Review the terms of every component before distributing.

## Components

The launcher expects ArtCraft apps in the ArtCraft subfolder, with LibreOffice, OBS and kdenlive alongside it. The PDF assembly page works locally after setup. It may discard PDF forms, bookmarks, signatures and links. OCR accuracy varies and initial model loading can take several minutes.

[ArtCraft animation](https://github.com/storytold/AniCraft) · [EffectCraft](https://github.com/storytold/effectcraft) · [LibreOffice](https://www.libreoffice.org/) · [OBS](https://github.com/obsproject/obs-studio) · [Kdenlive](https://github.com/KDE/kdenlive) · [pdf-lib](https://github.com/Hopding/pdf-lib)
