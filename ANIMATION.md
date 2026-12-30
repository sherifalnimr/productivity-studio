# Animation compatibility audit

**Verdict** — Both programs can render animation. Neither provides complete compatibility with its Adobe counterpart. Tests used the staged Apple silicon executables from Productivity Studio. REA identified both GUI binaries as universal Mach-O files. Runtime tests used their companion command-line engines. GUI interactions and Adobe-side playback were not tested.

## AniCraft 0.3.0 and Adobe Animate

Created a new 320 × 180 document at 12 fps, drew an ellipse at 12 positions on blank keyframes, saved the native project and reopened it for GIF, animated PNG and animated WebP export. Pillow decoded 12 distinct RGB frames in each file. The GIF is in tests. This exercises frame-by-frame animation, not automatic tweening.

The engine lists 406 commands and 11 export choices. Other listed outputs include single PNG and SVG, PNG and SVG sequences, sprite sheet, video, Lottie and HTML. Registration alone does not establish working output.

The [versioned feature checklist](https://github.com/storytold/AniCraft/blob/v0.3.0/docs/parity.md) covers drawing, library, timeline, tweening, bones, camera, layers, effects, sound, scripting, sharing, accessibility, import and publishing. Its summary counts differ from the detailed rows, so avoid a single percentage. See [Adobe Animate Help](https://helpx.adobe.com/animate/desktop.html) for the reference workflows.

| Workflow | Result |
|---|---|
| Frame-by-frame drawing and playback files | Passed the bouncing ball test |
| Nested symbols, layers, camera, easing and rigging | Not independently exercised |
| Animate motion tween import | Upstream reports lost paths and curves |
| Reusable motion presets, 3D tween properties, tween-to-frame conversion | Listed as missing |
| Asset Warp and mixed Arabic/Latin editing | Listed as partial |
| Script-controlled armatures and full ActionScript runtime | Incomplete |
| HTML and Lottie publishing | Registered, browser fidelity untested |

## EffectCraft 0.27.0 and After Effects

The engine exposed 770 commands. It rendered two different 320 × 180 PNG frames at frames 1 and 15, then exported a 480 × 270 silent half-second H.264 MP4. ffprobe confirmed 15 frames. The test used the built-in intro and software rendering.

**AEP exchange lost information.** Default export refused the demo, flagging five text layers, three shape layers, one camera, four lights, 15 3D layers, one transform property and 43 timing roundings. These categories can overlap. Allowing losses on a disposable copy produced an AEP which EffectCraft reimported as three compositions. Opening that file in After Effects and importing an Adobe-authored project remain untested. Keep the native master.

The [upstream assessment](https://github.com/storytold/effectcraft/blob/v0.27.0/docs/target-app-parity.md) predates some app changes. Its claim that AEP cannot open is outdated for this self-generated example. Its estimates are not measured compatibility scores for this build. [Adobe After Effects Help](https://helpx.adobe.com/after-effects/user-guide.html) describes the reference features.

| Area | Remaining verification |
|---|---|
| Compositing, layers and footage | Cross-app blend and color comparisons |
| Graph editor, puppet animation, expressions and scripts | Editing, timing and script compatibility |
| Masks, rotoscoping, tracking and AI | Edge quality, tracking accuracy and workflow coverage |
| Text, effects, presets and plug-ins | Typography, parameter matching and third-party compatibility |
| 3D models, cameras and lights | Rendering and project exchange fidelity |
| Preview, cache, audio and export | GPU performance, sync, long renders and other codecs |

Run `bash tests/check.sh` using installed apps, Python with Pillow and ffprobe. No Adobe installation is required for this limited test.
