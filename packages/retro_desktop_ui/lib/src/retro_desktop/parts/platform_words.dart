// Material's and Cupertino's localizations, which RetroDesktopApp gives an app's own Material or Cupertino widgets
// until 5.0: material_ui's and cupertino_ui's translations in the app's language where they have it, and English
// elsewhere. The look's parts no longer read them.
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoLocalizations,
        DefaultCupertinoLocalizations,
        GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

/// Material's localizations for the parts' machinery (a field's editable, its selection handles, a route):
/// material_ui's translation in the app's language, else English. Typed loosely so the parts library names no
/// Material type.
@Deprecated(
  "Removed in retro_desktop_ui 5.0: RetroDesktopApp and RetroDesktopTheme install what Retro Desktop's parts need; give "
  "your own Material or Cupertino widgets flutter_localizations' delegates. This was deprecated in retro_desktop_ui 4.1.0.",
)
const LocalizationsDelegate<Object?> retroDesktopMaterialWords =
    _MaterialWords();

/// Cupertino's localizations for the parts' machinery: cupertino_ui's translation in the app's language, else
/// English.
@Deprecated(
  "Removed in retro_desktop_ui 5.0: RetroDesktopApp and RetroDesktopTheme install what Retro Desktop's parts need; give "
  "your own Material or Cupertino widgets flutter_localizations' delegates. This was deprecated in retro_desktop_ui 4.1.0.",
)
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

/// Flutter's widgets localizations for any locale: English, read in the direction of the locale's language (right to left for
/// Arabic, Persian, Hebrew, Urdu and the like), so a `RetroDesktopApp` in such a language lays out from the right
/// without the app adding Flutter's own translations. An app's own `WidgetsLocalizations` delegate comes first and wins.
const LocalizationsDelegate<Object?> retroDesktopWidgetsLocalizationsDelegate =
    _WidgetsWords();

/// The same as [retroDesktopWidgetsLocalizationsDelegate].
@Deprecated(
  'Use retroDesktopWidgetsLocalizationsDelegate. This was deprecated in retro_desktop_ui 4.1.0.',
)
const LocalizationsDelegate<Object?> retroDesktopWidgetsWords =
    retroDesktopWidgetsLocalizationsDelegate;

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

/// [child] with [retroDesktopMaterialWords] and [retroDesktopCupertinoWords] where the app gives none of Material's or
/// Cupertino's localizations, as RetroDesktopTheme gave them in 4.0.0 to the app's own Material or Cupertino widgets
/// (and gives them until 5.0). The app's reading direction stands under them.
Widget retroDesktopPlatformWordsUnder(BuildContext context, Widget child) {
  final missing = <LocalizationsDelegate<Object?>>[
    if (Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) ==
        null)
      // ignore: deprecated_member_use_from_same_package
      retroDesktopMaterialWords,
    if (Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ) ==
        null)
      // ignore: deprecated_member_use_from_same_package
      retroDesktopCupertinoWords,
  ];
  if (missing.isEmpty) return child;
  final direction = Directionality.maybeOf(context);
  final kept = direction == null
      ? child
      : Directionality(textDirection: direction, child: child);
  return Localizations.maybeLocaleOf(context) == null
      ? Localizations(
          locale: const Locale('en'),
          delegates: [...missing, DefaultWidgetsLocalizations.delegate],
          child: kept,
        )
      : Localizations.override(
          context: context,
          delegates: missing,
          child: kept,
        );
}
