// The Material and Cupertino words Comic's theme gives where the app gives none: the machinery under a field (the
// editable text, its selection on iOS, a raised route) asks for them, and an app on flutter_localizations gives
// Flutter's types, never material_ui's or cupertino_ui's. These load material_ui's and cupertino_ui's own translations
// for the app's locale, and English for a locale they don't know.
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoLocalizations,
        DefaultCupertinoLocalizations,
        GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show
        DefaultMaterialLocalizations,
        GlobalMaterialLocalizations,
        MaterialLocalizations;

/// The Material localizations for the current locale, with English as the fallback.
@Deprecated(
  'ComicApp and ComicTheme install the Material localizations Comic\'s parts need; an app\'s own Material widgets take '
  'GlobalMaterialLocalizations.delegate. This was deprecated in comic_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<MaterialLocalizations> comicMaterialWordsDelegate =
    _MaterialWords();

/// The Cupertino localizations for the current locale, with English as the fallback.
@Deprecated(
  'ComicApp and ComicTheme install the Cupertino localizations Comic\'s parts need; an app\'s own Cupertino widgets take '
  'GlobalCupertinoLocalizations.delegate. This was deprecated in comic_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<CupertinoLocalizations>
comicCupertinoWordsDelegate = _CupertinoWords();

class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.isSupported(locale)
      ? GlobalMaterialLocalizations.delegate.load(locale)
      : DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.isSupported(locale)
      ? GlobalCupertinoLocalizations.delegate.load(locale)
      : DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}

/// Flutter's widget words for any locale: English, read in the direction of the locale's language (right to left for
/// Arabic, Persian, Hebrew, Urdu and the like), so a `ComicApp` in such a language lays out from the right without the
/// app adding Flutter's own translations. An app's own `WidgetsLocalizations` delegate comes before it and wins.
const LocalizationsDelegate<WidgetsLocalizations>
comicWidgetsLocalizationsDelegate = _WidgetsWords();

/// Flutter's widget words for any locale, read in the direction of the locale's language.
@Deprecated(
  'Use comicWidgetsLocalizationsDelegate. This was deprecated in comic_ui 4.1.0.',
)
const LocalizationsDelegate<WidgetsLocalizations> comicWidgetsWordsDelegate =
    comicWidgetsLocalizationsDelegate;

class _WidgetsWords extends LocalizationsDelegate<WidgetsLocalizations> {
  const _WidgetsWords();

  // The languages written right to left, as Flutter's own translations list them.
  static const _rightToLeft = {'ar', 'fa', 'he', 'ps', 'sd', 'ur', 'yi'};

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _rightToLeft.contains(locale.languageCode)
            ? const _DirectedWidgetsWords(TextDirection.rtl)
            : const DefaultWidgetsLocalizations(),
      );

  @override
  bool shouldReload(_WidgetsWords old) => false;
}

class _DirectedWidgetsWords extends DefaultWidgetsLocalizations {
  const _DirectedWidgetsWords(this.textDirection);

  @override
  final TextDirection textDirection;
}
