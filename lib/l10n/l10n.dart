import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// 'ar' or 'en': picks reciter/surah names from the catalog.
  String get lang => Localizations.localeOf(this).languageCode;
}
