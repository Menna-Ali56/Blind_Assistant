import 'package:flutter/widgets.dart';

import '../constants/app_languages.dart';

/// Extra space between letters breaks joined Arabic words
double? letterTrackingOf(BuildContext context, double tracking) =>
    Localizations.localeOf(context).languageCode == AppLanguages.arabic
    ? null
    : tracking;
