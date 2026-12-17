# Todo App

A two-screen to-do list app built with Flutter.

**Demo video:** _add Loom link here_

## Features

### Todo List (`/`)

- Shows every todo with its title, a checkbox and its due date (if set). Overdue dates show in red.
- Tap the checkbox to mark a todo done or not done; done todos are struck through.
- Tap a todo to open its detail screen.
- Delete with the delete icon, or swipe left, then tap **UNDO** to bring it back.
- Swipe right to toggle done.
- The **+** button opens the detail screen for a new todo.
- An empty list shows a short message and an **Add your first todo** button.
- Filter by All, Active or Done, with a progress card showing how many are done.

### Todo Detail (`/todo/new` and `/todo/:id`)

- Fields: title (required), note (optional) and due date (optional, chosen with a date picker).
- **Save** stores the todo and returns to the list. It's disabled while the title is empty.
- An existing todo has a **Delete** button (with Undo back on the list).
- An id that doesn't exist shows **Todo not found**.
- Leaving with unsaved changes asks before discarding them.

### General

- **Themes**: Light, Dark or System mode, plus 5 accent colours.
- **Saved on the device**: todos and theme choices are still there after a restart.
- **Animations**: page transitions, a Hero animation from the + button to Save, checkbox and strike-through changes, new rows fading in, and an animated progress bar.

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
