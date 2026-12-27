import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/theme/app_theme.dart';
import 'core/providers.dart';
import 'features/settings/theme_settings.dart';
import 'features/share/share_controller.dart';
import 'features/share/share_overlay_page.dart';
import 'l10n/app_localizations.dart';

/// Entry point for the share overlay (android ShareActivity.kt).
@pragma('vm:entry-point')
Future<void> shareMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  // This container belongs to the short-lived ShareActivity engine. Start
  // persistence while preferences load, before building the first frame.
  final loadingPrefs = SharedPreferences.getInstance();
  late final SharedPreferences prefs;
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWith((_) => prefs)],
  );
  container.read(shareControllerProvider);
  prefs = await loadingPrefs;
  runApp(
    UncontrolledProviderScope(container: container, child: const ShareApp()),
  );
}

class ShareApp extends ConsumerWidget {
  const ShareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeSettingsProvider);
    Widget app(Color accent) => MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(accent),
      darkTheme: AppTheme.dark(accent, amoled: theme.amoled),
      themeMode: theme.mode,
      color: Colors.transparent,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Always English, even when the phone is set to Bangla.
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ShareOverlayPage(),
    );
    if (!theme.dynamicColor) return app(theme.accent);
    return DynamicColorBuilder(
      builder: (light, _) => app(accentFor(theme, light?.primaryContainer)),
    );
  }
}
