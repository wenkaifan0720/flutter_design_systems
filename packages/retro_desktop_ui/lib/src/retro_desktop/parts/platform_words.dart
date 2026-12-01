// The published package's twin of lib/src/retro_desktop/parts/platform_words.dart (in the module,
// lib/design_system/platinum/parts/platform_words.dart): the Material and Cupertino
// words the theme gives the parts' machinery (a text field's editable, its selection handles, a route) when the app
// supplies none of material_ui's or cupertino_ui's own. An app's flutter_localizations gives package:flutter's types,
// never these, so the look loads material_ui's and cupertino_ui's translations itself, in the app's language where
// they have it, and English elsewhere: a missing set never throws.
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoLocalizations,
        DefaultCupertinoLocalizations,
        GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

/// Material's words for the parts' machinery (a field's editable, its selection handles, a route): material_ui's
/// translation in the app's language, else English. Typed loosely so the parts library names no Material type.
const LocalizationsDelegate<Object?> retroDesktopMaterialWords =
    _MaterialWords();

/// Cupertino's words for the parts' machinery: cupertino_ui's translation in the app's language, else English.
const LocalizationsDelegate<Object?> retroDesktopCupertinoWords =
    _CupertinoWords();

class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.isSupported(locale)
      ? GlobalMaterialLocalizations.delegate.load(locale)
      : DefaultMaterialLocalizations.load(locale);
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
      : DefaultCupertinoLocalizations.load(locale);
  @override
  bool shouldReload(_CupertinoWords old) => false;
}

/// Flutter's widget words for any locale: English, read in the direction of the locale's language (right to left for
/// Arabic, Persian, Hebrew, Urdu and the like), so a `RetroDesktopApp` in such a language lays out from the right
/// without the app adding Flutter's own translations. An app's own `WidgetsLocalizations` delegate comes first and wins.
const LocalizationsDelegate<Object?> retroDesktopWidgetsWords = _WidgetsWords();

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
