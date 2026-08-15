# English Books Users

Small Flutter app to manage a local JSON file. Features:

- Auto-load `efb5e.json` from the project or app container
- List books and users
- Create, edit and delete books and users locally
- Export JSON (copy to clipboard)

Usage

1. Open the project in VS Code: `englishbooksusers` folder.
2. Place your JSON file `efb5e.json` in the project root. The app will search upwards from the runtime working directory and load it automatically.
3. Install packages:

```bash
flutter pub get
```

4. Run the app (choose target platform):

```bash
flutter run -d macos
```

# Notes

- The app now loads data from the local `efb5e.json` file. To persist changes back to an external store, use the Export JSON button and upload the resulting JSON manually where needed.
# englishbooksusers

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
