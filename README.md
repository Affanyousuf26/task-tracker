# task_tracking

A new Flutter project.

## Windows Run

1. `flutter config --enable-windows-desktop`
2. `flutter pub get`
3. `flutter run -d windows`

## Windows Startup Install

Run this once from PowerShell:

```powershell
.\scripts\install_windows_startup.ps1
```

The script builds the Windows release, creates a `Task Tracker` shortcut on the desktop, registers the app to open automatically when you sign in to Windows, and launches it once.

Notes:
- Desktop builds use an FFI-backed SQLite database (`sqflite_common_ffi`).
- Notifications are initialized on desktop when supported by the platform.
- On Windows, the app runs as a small always-on-top window, shows on startup, and minimizes to the system tray on close.
- Auto-launch is enabled for the current user on Windows login.
- Task lists and overdue counts update live from the local database and refresh once per minute for time-based changes.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
