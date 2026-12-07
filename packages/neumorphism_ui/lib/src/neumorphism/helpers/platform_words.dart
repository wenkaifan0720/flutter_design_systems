// The words of the platform machinery under the look, for an app that gives none: Material's (the editable, a route)
// and, on iOS, Cupertino's (a field's menu, its magnifier). The look shows neither, but a part under it throws without
// them. They follow the app's language where material_ui and cupertino_ui translate it, and are English elsewhere.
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
