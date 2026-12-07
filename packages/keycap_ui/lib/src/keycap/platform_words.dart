// Material's and Cupertino's English localizations, which KeycapTheme gives an app's own
// Material or Cupertino widgets where the app gives none, as 4.0.0 did. 5.0 stops giving them: an app
// that uses Material or Cupertino widgets adds their delegates itself.
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;

/// Material's English localizations, in every language.
const LocalizationsDelegate<MaterialLocalizations> keycapMaterialEnglish =
    _EveryLocale(DefaultMaterialLocalizations.load);

/// Cupertino's English localizations, in every language.
const LocalizationsDelegate<CupertinoLocalizations> keycapCupertinoEnglish =
    _EveryLocale(DefaultCupertinoLocalizations.load);

/// [child] with [keycapMaterialEnglish] and [keycapCupertinoEnglish] where the app gives
/// none of Material's or Cupertino's. The app's reading direction stands under them.
Widget keycapPlatformWordsUnder(BuildContext context, Widget child) {
  if (Localizations.maybeLocaleOf(context) == null) return child;
  final missing = <LocalizationsDelegate<Object?>>[
    if (Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) ==
        null)
      keycapMaterialEnglish,
    if (Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ) ==
        null)
      keycapCupertinoEnglish,
  ];
  if (missing.isEmpty) return child;
  final direction = Directionality.maybeOf(context);
  return Localizations.override(
    context: context,
    delegates: missing,
    child: direction == null
        ? child
        : Directionality(textDirection: direction, child: child),
  );
}

// A delegate for every language, loading with [_load].
class _EveryLocale<T> extends LocalizationsDelegate<T> {
  const _EveryLocale(this._load);

  final Future<T> Function(Locale locale) _load;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => _load(locale);

  @override
  bool shouldReload(_EveryLocale<T> old) => false;
}
