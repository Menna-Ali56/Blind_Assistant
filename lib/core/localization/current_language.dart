import 'package:flutter/foundation.dart';

import '../constants/app_languages.dart';

/// The chosen language, screens listen to it and speech reads it every time
final ValueNotifier<AppLanguage> currentLanguage = ValueNotifier(
  AppLanguage.arabic,
);

/// What every module uses when it is not given its own language
String defaultLanguageCode() => currentLanguage.value.code;
