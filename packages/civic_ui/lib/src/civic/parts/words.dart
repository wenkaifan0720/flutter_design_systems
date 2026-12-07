import 'package:flutter/widgets.dart';

// Civic's chrome words: Civic's own house word in English, the platform's
// word in another language, where the platform has one. The platform's
// words are ui_core's and Material's; CivicTheme installs Material's when
// the app gives none (parts/platform_words.dart).

/// Whether the app speaks English, where Civic says its own house words.
bool civicEnglish(BuildContext context) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

/// [house] in English, else [platform]: the platform's word for the same
/// thing in the app's language.
String civicLocalizedText(
  BuildContext context,
  String house,
  String platform,
) => civicEnglish(context) ? house : platform;

/// The same as [civicLocalizedText].
@Deprecated('Use civicLocalizedText. This was deprecated in civic_ui 4.1.0.')
String civicWord(BuildContext context, String house, String platform) =>
    civicLocalizedText(context, house, platform);
