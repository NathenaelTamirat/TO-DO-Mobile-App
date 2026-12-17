# Todo App

A two-screen to-do list app built with Flutter.

**Demo video:** _add Loom link here_

## Features

- **Add tasks** with a title and optional notes.
- **Mark tasks done**: tap the circle, or swipe a task right.
- **Delete with Undo**: swipe a task left, or delete it from the edit screen, then tap **UNDO** to bring it back.
- **Edit tasks**: tap a task to change its title or notes.
- **Filter** by All, Active or Done.
- **Progress card** showing how many tasks are done.
- **Unsaved-changes prompt** when leaving the edit screen without saving.
- **Themes**: Light, Dark or System mode, plus 5 accent colours.
- **Saved on the device**: tasks and theme choices are still there after a restart.
- **Animations**: page transitions, a Hero button animation, an animated checkbox, new rows fading in, and an animated progress bar.

## Tech stack

| | |
| --- | --- |
| Framework | Flutter 3.47 (Dart 3.13) |
| UI | Material 3 |
| State management | [provider](https://pub.dev/packages/provider) (`ChangeNotifier`) |
| Local storage | [shared_preferences](https://pub.dev/packages/shared_preferences) |
| Navigation | Named routes with `onGenerateRoute` |
| Testing | `flutter_test` (unit and widget tests) |

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47 or newer
- One place to run it: an Android emulator or phone, an iOS simulator (needs Xcode), or Google Chrome

Check your setup with:

```bash
flutter doctor
```

### Install

```bash
git clone https://github.com/NathenaelTamirat/todo-app.git
cd todo-app
flutter pub get
```

### Run

```bash
flutter devices          # list available devices
flutter run              # run on the default device
flutter run -d chrome    # or run in Chrome
```

While it's running, press `r` to hot reload, `R` to hot restart, or `q` to quit.

### Test

```bash
flutter test
```
