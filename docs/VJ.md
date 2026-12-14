# Live / VJ

Open the single HTML file, enter the show and press **G**. Expand **Live / VJ** at the bottom of Controls. Everything starts closed. No MIDI or microphone permissions are requested by these controls until you connect. Rehearse with the actual laptop, display and controller. **Mac has not been tested.**

## Send a clean picture

1. Plug in the projector or LED processor and extend your desktop. Start at 1920 × 1080 with Balanced quality. The live fps beside the tempo is a short average of rendered frames in the main window. Frame rate depends on scene, screen size and GPU. Try Saver if transitions stutter. A 60 Hz screen does not guarantee a 60 fps render.
2. Choose **fit screen**, **16:9**, **9:16**, **4:3** or **custom**. Custom width and height specify a ratio. The canvas fits inside the available screen with black bars, without stretching. Match the control window to the projector for best use of its pixels.
3. For one window, drag it to the projector and press **F**, then **P**. Performance mode hides the cursor, controls, beat monitor, hints and notifications. **P** or **Esc** brings the interface back. If the browser uses Esc to leave fullscreen first, press P. On touch, hold the top left corner for one second.
4. To keep the controls on your laptop, use **open output window** on a supported desktop browser. Allow pop-ups for the file. Drag the new window to the projector, then double-click inside it or press **F**. It shows the same canvas as muted video. Audio stays on the laptop. Close it from either window. Only the main window needs the MIDI and mixer connections.

Keep the main tab visible and the laptop awake. Hiding, minimizing or covering the source window may pause or throttle the browser. The projector window takes its resolution from the main canvas, fits it inside the projector and can add capture latency. No capture stream runs while it is closed. Use the single-window route if capture stalls or you need lower latency. Browser and operating system prompts can still appear. Set permissions before the audience arrives.

| Key | Action |
| --- | --- |
| G · ? | Controls · Help |
| P · Esc | Toggle performance mode · leave it |
| J | Fade the picture to black or back in either window. Audio and scene time continue. |
| U | Hold the current scene against automatic changes. Press again to release. Drops stay on the held scene. Manual scene changes still work. |
| F | Toggle fullscreen in the focused window |
| T | Tap tempo. Select **tap** for a continuous tapped grid. |
| ← · → or N · 1–9 | Previous · next · direct scene |
| B · K · C | Trigger a drop · cycle folds · change palette |
| A or S | Toggle Auto Show |

Use the main window for performance keys. Click outside a text field or selector first. While performing, leave with P before opening controls, the library or Help. **Blackout affects the displayed picture.** A direct canvas recording can still see frames during a fade. Use the projected window for a capture that includes blackout.

## Feed the mixer

Connect an audio interface with a line input. In **mixer input**, select **start input**. Grant microphone permission, then select the device. This replaces the current music source. The meter shows peak level after trim. Raise trim until peaks are healthy and back off if they reach the red end. Lower the interface gain if the incoming signal is already clipped. The live input feeds the visuals and recording bus without playing back through the speakers. **Stop input** releases the track. Ordinary mic, file and computer-audio playback keep their usual settings.

## Learn pads and knobs

Use **Chrome or Edge** with [Web MIDI](https://developer.mozilla.org/en-US/docs/Web/API/Web_MIDI_API). Browser support, a secure context and permission are required. The MIDI controls are hidden when the API is absent. If permission is blocked, check the browser's device permissions and open the file directly, outside an embedded frame.

1. Select **connect MIDI** and choose the controller input. It must send notes for pads and absolute 7-bit control changes (CC) for knobs. A single input carries controls and clock.
2. Click a pad target, then press its pad. For a direct jump, choose the numbered scene first and click **learn scene**. Scene assignments follow the scene key if the list changes. For a knob, click its target and turn the knob. Zoom, speed, energy and glow glide to the new value. Fold counts change in steps. Turning auto folds hands folding back to the automatic setting.
3. The learning event assigns the control without firing it. Click again to cancel. Each target gets one message and each message one target. `n36 · 2` means note 36 on channel 2. Reusing that message moves the assignment. Velocity zero and note-off messages do nothing.
4. Mappings are saved locally. **Export** a JSON backup before moving files, changing browsers or switching machines. **Import** replaces the map after validation. **Clear all** needs a second click. Connect the controller again on each visit. Performance mode, hold, blackout, framing, input, trim and clock selection start fresh.

## Set tempo

- **audio** follows the existing analyser. It is the default.
- **tap** uses the tap button, mapped pad or T. Give it at least two steady taps. The button and mapped pad select tap mode directly. T switches a selected MIDI clock to tap. In audio mode T keeps its original tempo correction.
- **MIDI clock** follows the selected input at 24 pulses per quarter note. Send Start on beat one for bar alignment. Start resets phase, Stop releases the grid, and Continue resumes counting. If the clock disappears for half a second, the visualizer falls back to audio. Restart the transport to align the first downbeat again. Watch the BPM and lock indicator before switching live.

Clock controls beat and four-beat bar phase. Audio still drives impacts, spectral response and musical events. This is a tempo source, without song-position seeking or transport control over local files.

## Route to another VJ app

Psychonautica has no native Spout, Syphon or NDI sender. In OBS Studio, use Window Capture on the output window, or [macOS Screen Capture in window mode](https://obsproject.com/kb/macos-screen-capture-source). Crop the window frame, disable cursor capture and check blackout on the receiving end. Install compatible tools before the show.

- **Spout on Windows** — install the [Spout2 OBS plugin](https://knowledge.offworld.live/en/articles/5059810-spout-plugin-for-obs-studio). Start Spout Output in OBS Tools. Select that sender in the receiving app on the same GPU.
- **NDI** — install [DistroAV](https://github.com/DistroAV/DistroAV) and its matching NDI runtime. Enable main output or a dedicated source output. Choose the NDI sender at the destination.
- **Syphon on macOS** — route that NDI feed through [NDISyphon](https://docs.vidvox.net/ndisyphon/) and choose its Syphon server in the VJ app. Allow for the extra conversion.

These are external workflows. The visualizer runs offline by itself. The bridges, projector hardware and live MIDI hardware still need a venue test.

## Prepare 4K loops

Open **Studio**, choose a local song, set **In** and **Out** in seconds and preview the range. For eight bars of 4/4 at 120 BPM, select 16 seconds. Choose **4K** (3840 × 2160) and 24, 30 or 60 fps, then **Make video**. The offline renderer draws each frame and may take longer than the clip plays. Check encoder support with a short test. Set the clip to loop in your VJ software and check the join. A whole number of beats helps with timing, but the first and last images may need a crossfade.

Bring your own visuals with a [scene pack](SCENE-PACKS.md) or [make a scene](MAKE-A-SCENE.md). Load trusted packs in Controls → Scenes → Add pack before assigning scene pads.
