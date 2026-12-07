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

// The words of the Material and Cupertino libraries Civic is built on, which
// CivicTheme gives its parts (a text field's menu, a sheet's spoken name)
// when the app gives none of those libraries' own: an app on Flutter's
// MaterialApp with flutter_localizations gives Flutter's types, never these.
// material_ui's and cupertino_ui's own translations for the locales they
// know, English for the rest.

/// Material's words for any locale: material_ui's translation where it has
/// one, else English.
///
/// Typed as any delegate, so Civic's API names no Material type.
@Deprecated(
  'CivicApp and CivicTheme install the Material localizations Civic\'s parts need; an app\'s own Material widgets take '
  'GlobalMaterialLocalizations.delegate. This was deprecated in civic_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<Object?> civicMaterialWords = _MaterialWords();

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

/// Cupertino's words for any locale: cupertino_ui's translation where it has
/// one, else English. A text field's menu on iOS reads them.
///
/// Typed as any delegate, so Civic's API names no Cupertino type.
@Deprecated(
  'CivicApp and CivicTheme install the Cupertino localizations Civic\'s parts need; an app\'s own Cupertino widgets take '
  'GlobalCupertinoLocalizations.delegate. This was deprecated in civic_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<Object?> civicCupertinoWords = _CupertinoWords();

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

/// Flutter's widget words for any locale: English, read in the direction of
/// the locale's language (right to left for Arabic, Persian, Hebrew, Urdu
/// and the like), so a [CivicApp] in such a language lays out from the right
/// without the app adding Flutter's own translations. An app's own
/// `WidgetsLocalizations` delegate comes before it and wins.
const LocalizationsDelegate<Object?> civicWidgetsLocalizationsDelegate =
    _WidgetsWords();

/// The same as [civicWidgetsLocalizationsDelegate].
@Deprecated(
  'Use civicWidgetsLocalizationsDelegate. This was deprecated in civic_ui 4.1.0.',
)
const LocalizationsDelegate<Object?> civicWidgetsWords =
    civicWidgetsLocalizationsDelegate;

class _WidgetsWords extends LocalizationsDelegate<WidgetsLocalizations> {
  const _WidgetsWords();

  // The languages written right to left, as Flutter's own translations list
  // them.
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
