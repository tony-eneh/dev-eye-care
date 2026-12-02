# Dev Eye Care

Dev Eye Care is a Flutter eye care timer built for developers, for Linux desktop and Android.

It starts with the `20-20-20` rule by default: every 20 minutes, it prompts you to look at something 20 feet away for 20 seconds. You can also retune it into longer Pomodoro-style focus and break cycles.

## What is included

- Linux desktop and Android apps (Android notifies with sound)
- Optional web target kept buildable
- Alternating focus and break sessions
- Start, pause, reset, and skip controls
- Locally persisted timing preferences
- Desktop notifications on Linux when supported by the session

## Run locally

```bash
flutter run -d linux
```

To try the web build:

```bash
flutter run -d chrome
```

## Validate

```bash
flutter analyze
flutter test
flutter build linux
flutter build web
```

## Install the Linux build locally

Build the desktop bundle first:

```bash
flutter build linux
```

Then run the built app directly from:

```bash
build/linux/x64/release/bundle/dev_eye_care
```

In this WSL setup, the app was also installed locally under:

```bash
~/.local/opt/dev-eye-care
```

## Run on Android

```bash
flutter run -d android
flutter build apk --release
```

Android 13 and later asks for notification permission on first launch, so break reminders can sound.
