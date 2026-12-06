import 'package:flutter/widgets.dart';
import 'package:my_app/l10n/app_localizations.dart';

export 'package:my_app/l10n/app_localizations.dart';

/// Convenience extension required by Section 8.5 of the specification:
/// `context.l10n.settingsLanguage`
extension L10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
