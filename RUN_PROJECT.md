# Run MoirAI locally

Follow the [README setup](README.md#run-locally) to start FastAPI and the bundled Flutter app. If you change the Flutter code, the build script in the README copies the updated web build to the directory FastAPI serves.

## Optional Chrome extension

You can read and see in-app reminders without the extension. To try reminders on another tab in Chrome or Chromium, download the ZIP from the app's extension setup screen and extract it. Open `chrome://extensions`, enable Developer mode, choose **Load unpacked**, and select the extracted extension folder. Return to MoirAI and connect it from the setup screen.

Use `http://127.0.0.1:8000` for local testing. The extension accepts messages from origins listed in its manifest.

## Reminder timing

Product schedules reminders 10 and 20 minutes into a reading session. The reader's state determines where the cue appears. It can show as a small card while reading, an overlay while idle, or through the extension on another eligible tab. The behavior-triggered reminders are documented in [MoirAI Reactive](https://github.com/sarvvnaz/MoirAI-reactive).
