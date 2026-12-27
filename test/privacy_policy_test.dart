import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/app/app.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'helpers/test_app.dart';

class _Launcher extends UrlLauncherPlatform {
  final urls = <String>[];
  @override
  Null get linkDelegate => null;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    urls.add(url);
    return urls.length == 1;
  }
}

void main() {
  testWidgets('Settings and About launch the supplied privacy URL', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final original = UrlLauncherPlatform.instance;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    final launcher = _Launcher();
    UrlLauncherPlatform.instance = launcher;
    await tester.pumpWidget(
      ProviderScope(
        overrides: await testOverrides(),
        child: const LinkboxApp(),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in [
      'Settings',
      'Privacy policy',
      'About',
      'Privacy policy',
    ]) {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    expect(
      launcher.urls,
      List.filled(2, 'https://bluesamurai.app/project/linkly/privacy'),
    );
    expect(find.text('Couldn’t open this link.'), findsOneWidget);
  });
}
