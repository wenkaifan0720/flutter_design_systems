import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

// The words of the Material and Cupertino libraries Appliance is built on, which
// ApplianceTheme gives its parts (a text field's menu, its spoken hints) when the
// app gives none of those libraries' own. Here they are English in any
// locale.

/// Material's words for any locale: English.
///
/// Typed as any delegate, so Appliance's API names no Material type.
@Deprecated(
  'ApplianceApp and ApplianceTheme install the Material localizations Appliance\'s parts need; an app\'s own Material widgets take '
  'GlobalMaterialLocalizations.delegate. This was deprecated in appliance_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<Object?> applianceMaterialWords = _MaterialWords();

class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

/// Cupertino's words for any locale: English. A text field's menu on iOS
/// reads them.
///
/// Typed as any delegate, so Appliance's API names no Cupertino type.
@Deprecated(
  'ApplianceApp and ApplianceTheme install the Cupertino localizations Appliance\'s parts need; an app\'s own Cupertino widgets take '
  'GlobalCupertinoLocalizations.delegate. This was deprecated in appliance_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<Object?> applianceCupertinoWords =
    _CupertinoWords();

class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}

/// Flutter's widget words for any locale: English, read in the direction of
/// the locale's language (right to left for Arabic, Persian, Hebrew, Urdu
/// and the like), so a [ApplianceApp] in such a language lays out from the right
/// without the app adding Flutter's own translations. An app's own
/// `WidgetsLocalizations` delegate comes before it and wins.
const LocalizationsDelegate<Object?> applianceWidgetsLocalizationsDelegate =
    _WidgetsWords();

/// The same as [applianceWidgetsLocalizationsDelegate].
@Deprecated(
  'Use applianceWidgetsLocalizationsDelegate. This was deprecated in appliance_ui 4.1.0.',
)
const LocalizationsDelegate<Object?> applianceWidgetsWords =
    applianceWidgetsLocalizationsDelegate;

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
