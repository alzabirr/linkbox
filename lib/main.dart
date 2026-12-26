import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/providers.dart';
import 'share_main.dart' as overlay;

// ShareActivity starts a second engine in the root Dart library.
@pragma('vm:entry-point')
Future<void> shareMain() => overlay.shareMain();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const LinkboxApp(),
    ),
  );
}

/// The bundled fonts' SIL Open Font License, for About › Licenses.
Stream<LicenseEntry> _fontLicenses() async* {
  for (final (name, file) in [
    ('Bricolage Grotesque', 'OFL-BricolageGrotesque.txt'),
    ('Outfit', 'OFL-Outfit.txt'),
    ('Hind Siliguri', 'OFL-HindSiliguri.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      name,
    ], await rootBundle.loadString('assets/fonts/$file'));
  }
}
