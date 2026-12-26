# Linkly

Offline-first Android bookmark manager. The package and database retain the original Linkbox name.

Use Flutter 3.50 or later with Dart 3.14. Resolve both the app and the independent launcher icon tool before analyzing a fresh checkout.

```sh
flutter pub get
(cd tool/icons && dart pub get)
dart run build_runner build
flutter analyze
flutter test
flutter build apk --debug
```

After changing the icon assets, run the following from the project root.

```sh
dart --packages=tool/icons/.dart_tool/package_config.json tool/icons/generate.dart
```

See the [modernization report](docs/MODERNIZATION.md) for build verification and remaining limits. Release builds currently use the debug signing configuration. Keep them out of production.
