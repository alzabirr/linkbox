# Linkly modernization · 27 December 2026

## Outcome

The Android debug APK, release APK and release bundle built successfully. The release configuration still uses the debug key. These artifacts are for validation only. The app ID remains `com.example.linkbox`, version 1.0.0+1. No signing, publishing, global tool or production data changes were made.

## Toolchain

| Setting | At intake | Final |
|---|---|---|
| Installed Flutter stable / Dart | 3.50.4 / 3.14.4 | unchanged |
| Flutter constraint | implicit | >=3.50.0 |
| Dart constraint | ^3.13.7 | ^3.14.0 |
| Gradle wrapper | 9.5.0, already edited from 9.3.1 | 9.5.0 |
| Android Gradle Plugin | 9.1.1, already edited from 9.1.0 | 9.3.1 |
| Kotlin declaration | 2.4.0, Flutter reported 2.4.10 | 2.4.20, apply false |
| Built-in Kotlin / new Android DSL | both disabled | both enabled |
| Build JDK / Java and Kotlin targets | Temurin 21.0.13 / 17 | unchanged |
| Android minimum / compile / target | 24 / 36 / 36 | unchanged |
| Android Build Tools / NDK | 36.0.0 installed / 28.2.13676358 | unchanged, Flutter manages NDK |
| CMake | 3.22.1 installed | no app CMake pin or native C++ project |
| iOS minimum | 15.0 | unchanged |

The SDK floors reflect the resolved lockfile. Android versions follow the installed stable Flutter template and its supported tooling. API 37.1 is installed. Flutter still defaults to compile and target 36. No reason arose to increase phone minimums. The Android app uses built-in Kotlin. The settings declaration makes plugin resolution available without applying legacy KGP to the app. The broad SDK override for old Android plugins was removed.

## Changes and compatibility

- Reviewed the dry run before applying 54 Material import fixes. The official material_ui package now supplies widgets and generated localization delegates. Regenerated Drift and Riverpod output. Added braces to the mounted check in Restore. Bundled the Cupertino font requested by release compilation. No intentional changes to layout, navigation, theme, copy or animations.
- Removed home_widget after checking for Dart callers, native receivers and widget resources. Widgets appear in the roadmap only. Replaced media_store_plus with native Downloads writes on the existing file channel. Both packages triggered Flutter's legacy Kotlin warning and targeted Java 8. Final builds emitted neither warning.
- Android 10+ publishes completed MediaStore writes, removes incomplete inserts on write failure and returns the actual filename. Android 7–9 requests the existing storage permission on demand and creates unique files. The file channel runs off the main thread, avoids temporary plaintext copies and rejects paths and non-content read URIs. The file picker and old Linkbox backup lookup remain. Exported files are still plaintext in shared Downloads.
- A phone test found the secondary engine failed to resolve its Dart entry point. The root library now declares a retained shareMain function that forwards to the existing overlay. Database name, schema v2, shared isolate and v1 migration remain unchanged.
- Tests close owned database and HTTP resources, including the first database before simulating reinstall. The previous Drift multiple-instance warnings disappeared. Two channel tests cover permission denial and retry with a renamed file.
- The launcher icon generator requires cli_util 0.4.x. Isolating it under tool/icons freed the app to upgrade cli_util, jni_util, flutter_svg, vector_graphics_compiler and xml without overrides. See the root README for setup. The generator's help path was verified. No icons were regenerated.

## Remaining constraints and security

Both package graphs resolved all direct and development dependencies at their latest stable versions reported by Pub. The app has four constrained transitives.

| Package | Resolved | Newer | Constraint |
|---|---|---|---|
| cross_file | 0.3.5+5 | 0.4.1 | File picker, image picker and sharing packages require 0.3.x |
| material_color_utilities | 0.13.0 | 0.13.1 | Flutter SDK pin |
| test_api | 0.7.14 | 0.7.16 | flutter_test SDK pin |
| xml | 7.2.0 | 7.4.0 | vector_graphics_compiler 1.3.10 caps XML at 7.2.0 |
| cli_util, icon tool only | 0.4.2 | 0.6.2 | flutter_launcher_icons 0.14.4 requires ^0.4.1 |

Pub reported no applicable advisories or discontinued packages. Cached advisories for archive, http and shared_preferences_android list fixes below the resolved versions. This review does not establish the absence of vulnerabilities in native dependencies. The merged release manifest retains Internet and storage through API 28, plus the app-specific AndroidX receiver permission. No broad storage access was added. Preview requests still contact external sites. The privacy policy's claim that nothing leaves the phone should be reconciled with preview traffic and shared exports before publication.

## Verification and limits

| Check | Result |
|---|---|
| Baseline | 55 analyzer infos, all 57 tests passed with Drift warnings, debug APK built with toolchain and plugin warnings |
| flutter doctor -v | Android and Chrome available. Incomplete Xcode and missing CocoaPods |
| flutter clean, pub get, upgrade, outdated and code generation | completed |
| dart format --output=none --set-exit-if-changed . | 103 files checked, zero changes |
| flutter analyze and standalone tool analysis | no issues |
| flutter test | 59 passed, including schema migration, backup restoration and 2,000-link search |
| flutter build apk --debug | passed |
| flutter build apk --release | passed, 67.6 MB |
| flutter build appbundle --release | passed, 66.6 MB |
| flutter build web | passed, including Wasm dry run. Browser runtime and web database support unverified |
| Android 17 physical phone | isolated debug install, database open, first frame, duplicate-name backup writes, listing and Bangla round trip passed. After the entry point fix a cold app launch followed by a text share produced exactly one matching SQLite row |

Device testing used a separate application ID. The file check used a temporary harness, and the final share check used the regular app entry point. The test install and both synthetic backups were removed. No existing install was upgraded. Verify a signed upgrade on a disposable copy of production data, the legacy permission dialog on API 24–28, release-mode sharing, and visual parity in both languages before shipping. Automated tests do not establish pixel parity or real-world upgrade safety.

The documented target is Android. Apple builds and Swift Package Manager integration could not be verified without full Xcode. No custom Podfile was present. Linux and Windows builds require their respective hosts. No Apple or desktop project settings were changed.

## Reference material

The installed Flutter SDK templates, package manifests, published changelogs and Pub solver output were checked alongside [Flutter's Kotlin migration guide](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers), [Android Gradle Plugin compatibility](https://developer.android.com/build/releases/agp-9-3-0-release-notes), [Android shared storage](https://developer.android.com/training/data-storage/shared/media) and the [Material UI changelog](https://pub.dev/packages/material_ui/changelog).

## Resolved package inventory

Versions come from the original and final lockfiles. A dash means absent. The last column belongs to the standalone launcher icon tool.

| Package | Original | App | Icon tool | App scope |
|---|---|---|---|---|
| _fe_analyzer_shared | 111.0.0 | 112.0.0 | — | transitive |
| analyzer | 14.7.0 | 14.8.0 | — | transitive |
| analyzer_buffer | 0.3.4 | 0.3.4 | — | transitive |
| android_file_picker | 2.1.2 | 2.4.1 | — | transitive |
| archive | 4.5.2 | — | 4.8.3 | — |
| args | 2.7.0 | 2.7.0 | 2.7.0 | transitive |
| async | 2.13.1 | 2.13.1 | — | transitive |
| boolean_selector | 2.1.2 | 2.1.2 | — | transitive |
| build | 4.0.11 | 5.0.0 | — | transitive |
| build_config | 1.3.3 | 1.4.0 | — | transitive |
| build_daemon | 4.1.7 | 4.1.7 | — | transitive |
| build_runner | 2.16.2 | 2.17.2 | — | direct dev |
| built_collection | 5.1.2 | 6.0.0 | — | transitive |
| built_value | 8.13.0 | 8.13.1 | — | transitive |
| cached_network_image | 4.0.6 | 4.1.2 | — | direct main |
| cached_network_image_platform_interface | 5.0.3 | 5.0.5 | — | transitive |
| cached_network_image_web | 2.0.4 | 2.0.6 | — | transitive |
| characters | 1.4.1 | 1.4.1 | — | transitive |
| charcode | 1.4.0 | 1.4.0 | — | transitive |
| checked_yaml | 2.0.4 | 2.0.4 | 2.0.4 | transitive |
| cli_util | 0.4.2 | 0.6.2 | 0.4.2 | transitive |
| clock | 1.1.3 | 1.1.3 | — | transitive |
| code_assets | 2.1.0 | 2.2.0 | — | transitive |
| code_builder | 4.13.0 | — | — | — |
| collection | 1.19.1 | 1.19.1 | 1.19.1 | transitive |
| convert | 3.1.2 | 3.1.2 | — | transitive |
| cross_file | 0.3.5+5 | 0.3.5+5 | — | transitive |
| crypto | 3.0.8 | 3.0.8 | — | transitive |
| csslib | 1.0.2 | 1.0.2 | — | transitive |
| cupertino_icons | — | 2.0.0 | — | direct main |
| cupertino_ui | 1.1.5 | 1.1.8 | — | transitive |
| dart_style | 3.1.14 | 3.1.14 | — | transitive |
| dbus | 0.8.0 | 0.8.1 | — | transitive |
| drift | 2.35.3 | 2.36.0 | — | direct main |
| drift_dev | 2.35.2 | 2.36.0 | — | direct dev |
| drift_flutter | 0.3.1 | 0.3.1 | — | direct main |
| dynamic_color | 2.1.0 | 2.1.0 | — | direct main |
| fake_async | 1.3.3 | 1.3.3 | — | transitive |
| ffi | 2.2.0 | 2.2.0 | 2.2.0 | transitive |
| ffi_leak_tracker | 0.1.2 | 0.1.2 | — | transitive |
| file | 7.0.1 | 7.0.1 | — | transitive |
| file_picker | 13.3.0 | 13.6.3 | — | direct main |
| file_picker_darwin | 2.4.0 | 2.7.1 | — | transitive |
| file_picker_linux | 2.0.2 | 2.1.0 | — | transitive |
| file_picker_platform_interface | 4.2.0 | 4.5.0 | — | transitive |
| file_picker_web | 4.2.0 | 4.4.0 | — | transitive |
| file_selector_linux | 0.9.4+1 | 0.9.4+1 | — | transitive |
| file_selector_macos | 0.9.5+2 | 0.9.5+2 | — | transitive |
| file_selector_platform_interface | 2.7.0 | 2.7.0 | — | transitive |
| file_selector_windows | 0.9.3+6 | 0.9.3+6 | — | transitive |
| fixnum | 1.1.1 | 1.1.1 | — | transitive |
| flutter | 0.0.0 | 0.0.0 | — | direct main |
| flutter_cache_manager | 3.4.6 | 3.6.0 | — | transitive |
| flutter_launcher_icons | 0.14.4 | — | 0.14.4 | — |
| flutter_lints | 6.0.0 | 6.0.0 | 6.0.0 | direct dev |
| flutter_localizations | 0.0.0 | 0.0.0 | — | direct main |
| flutter_plugin_android_lifecycle | 2.0.35 | 2.0.35 | — | transitive |
| flutter_riverpod | 3.4.3 | 3.5.0 | — | direct main |
| flutter_svg | 2.3.2 | 2.6.0 | — | direct main |
| flutter_test | 0.0.0 | 0.0.0 | — | direct dev |
| flutter_web_plugins | 0.0.0 | 0.0.0 | — | transitive |
| freezed_annotation | 3.1.0 | 3.1.0 | — | transitive |
| glob | 2.2.0 | 2.2.0 | — | transitive |
| go_router | 18.1.2 | 18.2.1 | — | direct main |
| graphs | 2.3.2 | 2.3.2 | — | transitive |
| home_widget | 0.10.0 | — | — | — |
| hooks | 2.2.0 | 2.2.0 | — | transitive |
| html | 0.15.7 | 0.15.8 | — | direct main |
| http | 1.6.0 | 1.7.0 | — | direct main |
| http_multi_server | 3.2.3 | 3.2.3 | — | transitive |
| http_parser | 4.1.2 | 4.1.3 | — | transitive |
| image | 4.12.0 | — | 4.15.1 | — |
| image_picker | 1.2.4 | 1.2.4 | — | direct main |
| image_picker_android | 0.8.13+25 | 0.8.13+26 | — | transitive |
| image_picker_for_web | 3.1.1 | 3.1.1 | — | transitive |
| image_picker_ios | 0.8.13+14 | 0.8.13+16 | — | transitive |
| image_picker_linux | 0.2.2 | 0.2.2 | — | transitive |
| image_picker_macos | 0.2.2+1 | 0.2.2+1 | — | transitive |
| image_picker_platform_interface | 2.11.2 | 2.11.2 | — | transitive |
| image_picker_windows | 0.2.2 | 0.2.2 | — | transitive |
| intl | 0.20.3 | 0.20.3 | — | direct main |
| io | 1.1.0 | 1.1.0 | — | transitive |
| jni | 1.1.1 | 1.3.0 | — | transitive |
| jni_flutter | 1.0.4+1 | 1.1.1 | — | transitive |
| jni_util | 1.0.0 | 1.0.1 | — | transitive |
| json_annotation | 4.12.0 | 4.12.0 | 4.12.0 | transitive |
| leak_tracker | 11.0.2 | 11.0.2 | — | transitive |
| leak_tracker_flutter_testing | 3.0.10 | 3.0.10 | — | transitive |
| leak_tracker_testing | 3.0.2 | 3.0.2 | — | transitive |
| lints | 6.1.0 | 6.1.0 | 6.1.0 | transitive |
| listen | 1.0.1 | 1.0.1 | — | transitive |
| logging | 1.3.0 | 1.3.0 | — | transitive |
| matcher | 0.12.20 | 0.12.20 | — | transitive |
| material_color_utilities | 0.13.0 | 0.13.0 | — | transitive |
| material_ui | 1.9.0 | 1.14.0 | — | direct main |
| media_store_plus | 0.1.3 | — | — | — |
| meta | 1.19.0 | 1.19.0 | 1.19.0 | transitive |
| mime | 2.1.0 | 2.1.0 | — | transitive |
| mockito | 5.8.1 | — | — | — |
| native_toolchain_c | 0.19.5 | 0.19.7 | — | transitive |
| objective_c | 9.6.2 | 9.6.4 | — | transitive |
| octo_image | 2.1.3 | 2.3.0 | — | transitive |
| package_config | 3.0.0 | 3.0.0 | — | transitive |
| path | 1.9.1 | 1.9.1 | 1.9.1 | transitive |
| path_parsing | 1.1.0 | 1.1.0 | — | transitive |
| path_provider | 2.1.6 | 2.1.7 | — | direct main |
| path_provider_android | 2.3.1 | 2.3.2 | — | transitive |
| path_provider_foundation | 2.6.0 | 2.6.1 | — | transitive |
| path_provider_linux | 2.2.2 | 2.2.3 | — | transitive |
| path_provider_platform_interface | 2.1.3 | 2.1.3 | — | transitive |
| path_provider_windows | 2.3.0 | 2.3.1 | — | transitive |
| petitparser | 7.1.0 | 7.4.0 | — | transitive |
| platform | 3.2.0 | 3.2.0 | — | transitive |
| plugin_platform_interface | 2.1.8 | 2.1.8 | — | transitive |
| pool | 1.5.3 | 1.5.3 | — | transitive |
| posix | 6.5.4 | — | 6.5.4 | — |
| process | 5.0.6 | 5.0.6 | — | transitive |
| pub_semver | 2.2.1 | 2.2.1 | — | transitive |
| pubspec_parse | 1.7.0 | 1.7.0 | — | transitive |
| recase | 4.1.0 | 4.1.0 | — | transitive |
| record_use | 1.1.1 | 1.1.1 | — | transitive |
| riverpod | 3.4.3 | 3.5.0 | — | transitive |
| riverpod_analyzer_utils | 1.0.0-dev.12 | 1.0.0 | — | transitive |
| riverpod_annotation | 4.0.7 | 4.0.8 | — | direct main |
| riverpod_generator | 4.0.9 | 4.0.10 | — | direct dev |
| rxdart | 0.28.0 | 0.28.0 | — | transitive |
| share_plus | 13.3.1 | 13.3.1 | — | direct main |
| share_plus_platform_interface | 7.2.0 | 7.2.0 | — | transitive |
| shared_preferences | 2.5.6 | 2.5.6 | — | direct main |
| shared_preferences_android | 2.5.4 | 2.5.5 | — | transitive |
| shared_preferences_foundation | 2.6.1 | 2.6.2 | — | transitive |
| shared_preferences_linux | 2.4.1 | 2.4.1 | — | transitive |
| shared_preferences_platform_interface | 2.4.2 | 2.4.2 | — | transitive |
| shared_preferences_web | 2.4.3 | 2.4.3 | — | transitive |
| shared_preferences_windows | 2.4.1 | 2.4.1 | — | transitive |
| shelf | 1.4.3 | 1.4.3 | — | transitive |
| shelf_web_socket | 3.0.0 | 3.0.0 | — | transitive |
| sky_engine | 0.0.0 | 0.0.0 | — | transitive |
| source_gen | 4.3.1 | 4.3.1 | — | transitive |
| source_span | 1.10.2 | 1.10.2 | 1.10.2 | transitive |
| sqflite | 2.4.5 | 2.4.8 | — | transitive |
| sqflite_android | 2.4.5 | 2.4.8 | — | transitive |
| sqflite_common | 2.5.14 | 2.5.19 | — | transitive |
| sqflite_darwin | 2.4.4+1 | 2.4.6 | — | transitive |
| sqflite_platform_interface | 2.4.3 | 2.4.4+1 | — | transitive |
| sqlcipher_flutter_libs | 0.7.0+eol | 0.7.0+eol | — | transitive |
| sqlite3 | 3.8.0 | 3.9.4 | — | transitive |
| sqlite3_flutter_libs | 0.6.0+eol | 0.6.0+eol | — | transitive |
| sqlparser | 0.45.1 | 0.46.0 | — | transitive |
| stack_trace | 1.12.2 | 1.12.2 | — | transitive |
| state_notifier | 1.0.0 | 1.0.0 | — | transitive |
| stream_channel | 2.1.4 | 2.1.4 | — | transitive |
| stream_transform | 2.1.2 | 2.1.2 | — | transitive |
| string_scanner | 1.4.1 | 1.4.1 | 1.4.1 | transitive |
| synchronized | 3.5.0 | 3.6.1+3 | — | transitive |
| term_glyph | 1.2.2 | 1.2.2 | 1.2.2 | transitive |
| test_api | 0.7.14 | 0.7.14 | — | transitive |
| typed_data | 1.4.0 | 1.4.0 | — | transitive |
| url_launcher | 6.3.3 | 6.3.3 | — | direct main |
| url_launcher_android | 6.3.33 | 6.3.35 | — | transitive |
| url_launcher_ios | 6.4.2 | 6.4.2 | — | transitive |
| url_launcher_linux | 3.2.3 | 3.2.3 | — | transitive |
| url_launcher_macos | 3.2.6 | 3.2.6 | — | transitive |
| url_launcher_platform_interface | 2.3.2 | 2.3.2 | — | transitive |
| url_launcher_web | 2.4.3 | 2.4.3 | — | transitive |
| url_launcher_windows | 3.1.6 | 3.1.7 | — | transitive |
| uuid | 4.6.0 | 4.7.0 | — | transitive |
| vector_graphics | 1.2.5 | 1.3.2 | — | transitive |
| vector_graphics_codec | 1.1.13 | 1.2.0 | — | transitive |
| vector_graphics_compiler | 1.3.4 | 1.3.10 | — | transitive |
| vector_math | 2.4.4 | 2.4.4 | — | transitive |
| vm_service | 15.4.0 | 15.4.0 | — | transitive |
| watcher | 1.2.1 | 1.2.1 | — | transitive |
| web | 1.1.2 | 1.1.2 | — | transitive |
| web_socket | 1.0.1 | 1.0.1 | — | transitive |
| web_socket_channel | 3.0.3 | 3.0.3 | — | transitive |
| win32 | 6.4.0 | 6.4.0 | — | transitive |
| windows_file_picker | 2.0.1 | 2.2.0 | — | transitive |
| xdg_directories | 1.1.0 | 1.1.0 | — | transitive |
| xml | 7.0.1 | 7.2.0 | — | transitive |
| yaml | 3.1.4 | 3.1.4 | 3.1.4 | transitive |
| yaml_edit | 2.2.4 | 2.2.4 | — | transitive |

## File inventory

The wrapper change was already present. Settings and generated localization also had edits at intake. The pre-existing untracked Android problem report is unchanged.

```
README.md
android/app/src/main/kotlin/com/example/linkbox/MainActivity.kt
android/app/src/main/kotlin/com/example/linkbox/ShareActivity.kt
android/build.gradle.kts
android/gradle.properties
android/gradle/wrapper/gradle-wrapper.properties
android/settings.gradle.kts
docs/MODERNIZATION.md
lib/app/app.dart
lib/app/router.dart
lib/app/theme/app_theme.dart
lib/app/theme/tokens.dart
lib/app/theme/typography.dart
lib/core/db/database.dart
lib/core/db/tables.dart
lib/core/providers.dart
lib/core/repositories/collection_repository.dart
lib/core/repositories/data_repository.dart
lib/core/repositories/link_repository.dart
lib/core/services/backup_format.dart
lib/core/services/file_store.dart
lib/core/services/image_store.dart
lib/core/services/metadata_parser.dart
lib/core/services/metadata_service.dart
lib/core/utils/url_normalizer.dart
lib/core/widgets/app_icon.dart
lib/core/widgets/bold_button.dart
lib/core/widgets/bold_card.dart
lib/core/widgets/bold_chip.dart
lib/core/widgets/bold_search_field.dart
lib/core/widgets/bold_sheet.dart
lib/core/widgets/bold_switch.dart
lib/core/widgets/coming_soon.dart
lib/core/widgets/icon_box.dart
lib/core/widgets/link_card.dart
lib/core/widgets/link_picture.dart
lib/core/widgets/link_tile.dart
lib/core/widgets/main_nav_bar.dart
lib/core/widgets/mascot.dart
lib/core/widgets/page_header.dart
lib/core/widgets/scene_art.dart
lib/core/widgets/segmented_picker.dart
lib/features/collections/collection_detail_page.dart
lib/features/collections/collection_options_sheet.dart
lib/features/collections/collection_sheet.dart
lib/features/collections/collections_page.dart
lib/features/collections/move_sheet.dart
lib/features/data/data_controller.dart
lib/features/data/data_page.dart
lib/features/data/restore_page.dart
lib/features/data/result_toast.dart
lib/features/dev/widget_gallery_page.dart
lib/features/links/add_link_controller.dart
lib/features/links/add_link_sheet.dart
lib/features/links/clipboard_prompt.dart
lib/features/links/delete_dialog.dart
lib/features/links/edit_link_page.dart
lib/features/links/home_page.dart
lib/features/links/link_actions.dart
lib/features/links/link_menu_sheet.dart
lib/features/links/links_providers.dart
lib/features/links/quick_look_sheet.dart
lib/features/links/search_page.dart
lib/features/links/selection_bars.dart
lib/features/links/sort_sheet.dart
lib/features/links/undo_bar.dart
lib/features/onboarding/onboarding_page.dart
lib/features/settings/about_page.dart
lib/features/settings/accent_swatch.dart
lib/features/settings/settings_page.dart
lib/features/settings/theme_color_page.dart
lib/features/settings/theme_settings.dart
lib/features/settings/theme_settings.g.dart
lib/features/share/share_controller.dart
lib/features/share/share_overlay_page.dart
lib/l10n/app_localizations.dart
lib/main.dart
lib/share_main.dart
pubspec.lock
pubspec.yaml
test/backup_format_test.dart
test/collection_repository_test.dart
test/data_repository_test.dart
test/file_store_test.dart
test/helpers/test_app.dart
test/link_repository_test.dart
test/metadata_parser_test.dart
test/metadata_service_test.dart
test/migration_test.dart
test/multi_select_test.dart
test/onboarding_test.dart
test/quick_look_test.dart
test/share_and_clipboard_test.dart
test/url_normalizer_test.dart
test/widget_test.dart
tool/icons/generate.dart
tool/icons/pubspec.lock
tool/icons/pubspec.yaml
```
