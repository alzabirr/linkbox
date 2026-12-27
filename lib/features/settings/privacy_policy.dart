import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/link_opener.dart';
import '../../l10n/app_localizations.dart';

const _policyUrl = 'https://bluesamurai.app/project/linkly/privacy';

Future<void> openPrivacyPolicy(BuildContext context) async {
  try {
    if (await openLink(_policyUrl)) return;
  } on PlatformException {
    // A browser may be unavailable on this device.
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).couldNotOpen)),
  );
}
