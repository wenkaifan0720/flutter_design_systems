// Material's and Cupertino's words for an app that lists them: the look's parts no longer read them. They follow the
// app's language where material_ui and cupertino_ui translate it, and are English elsewhere.
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoLocalizations,
        DefaultCupertinoLocalizations,
        GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart'
    show
        DefaultMaterialLocalizations,
        GlobalMaterialLocalizations,
        Locale,
        LocalizationsDelegate,
        MaterialLocalizations,
        WidgetsLocalizations;
import 'package:flutter/widgets.dart';

/// Material's localized strings in the app's language where material_ui has it, English elsewhere.
@Deprecated(
  "Removed in neumorphism_ui 5.0: NeumorphicApp and NeumorphicTheme install what Neumorphism's parts need; give your own "
  "Material or Cupertino widgets flutter_localizations' delegates. This was deprecated in neumorphism_ui 4.1.0.",
)
const LocalizationsDelegate<MaterialLocalizations> neumorphicMaterialWords =
    _InLanguage<MaterialLocalizations>(
      GlobalMaterialLocalizations.delegate,
      DefaultMaterialLocalizations.delegate,
    );

/// Flutter's widgets localizations in the app's language (its reading direction: right to left in Arabic or Hebrew),
/// from the translations material_ui carries.
final LocalizationsDelegate<WidgetsLocalizations>
neumorphicWidgetsLocalizationsDelegate = GlobalMaterialLocalizations.delegates
    .whereType<LocalizationsDelegate<WidgetsLocalizations>>()
    .first;

/// The same as [neumorphicWidgetsLocalizationsDelegate].
@Deprecated(
  'Use neumorphicWidgetsLocalizationsDelegate. This was deprecated in neumorphism_ui 4.1.0.',
)
final LocalizationsDelegate<WidgetsLocalizations> neumorphicWidgetsWords =
    neumorphicWidgetsLocalizationsDelegate;

/// Cupertino's localized strings in the app's language where cupertino_ui has it, English elsewhere.
@Deprecated(
  "Removed in neumorphism_ui 5.0: NeumorphicApp and NeumorphicTheme install what Neumorphism's parts need; give your own "
  "Material or Cupertino widgets flutter_localizations' delegates. This was deprecated in neumorphism_ui 4.1.0.",
)
const LocalizationsDelegate<CupertinoLocalizations> neumorphicCupertinoWords =
    _InLanguage<CupertinoLocalizations>(
      GlobalCupertinoLocalizations.delegate,
      DefaultCupertinoLocalizations.delegate,
    );

/// [translated]'s strings for a locale it supports, else [english]'s in English.
class _InLanguage<T> extends LocalizationsDelegate<T> {
  const _InLanguage(this.translated, this.english);

  final LocalizationsDelegate<T> translated;
  final LocalizationsDelegate<T> english;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => translated.isSupported(locale)
      ? translated.load(locale)
      : english.load(const Locale('en'));

  @override
  bool shouldReload(_InLanguage<T> old) => false;
}

/// [child] with [neumorphicMaterialWords] and [neumorphicCupertinoWords] where the app gives none of Material's or
/// Cupertino's localizations, as NeumorphicTheme gave them in 4.0.0 to the app's own Material or Cupertino widgets
/// (and gives them until 5.0). The app's reading direction stands under them.
Widget neumorphicPlatformWordsUnder(BuildContext context, Widget child) {
  if (Localizations.maybeLocaleOf(context) == null) return child;
  final missing = <LocalizationsDelegate<Object?>>[
    if (Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) ==
        null)
      // ignore: deprecated_member_use_from_same_package
      neumorphicMaterialWords,
    if (Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ) ==
        null)
      // ignore: deprecated_member_use_from_same_package
      neumorphicCupertinoWords,
  ];
  if (missing.isEmpty) return child;
  final direction = Directionality.maybeOf(context);
  final kept = direction == null
      ? child
      : Directionality(textDirection: direction, child: child);
  return Localizations.override(
    context: context,
    delegates: missing,
    child: kept,
  );
}
