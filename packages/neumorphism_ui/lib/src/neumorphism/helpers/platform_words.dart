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

/// Material's words in the app's language where material_ui has it, English elsewhere.
const LocalizationsDelegate<MaterialLocalizations> neumorphicMaterialWords =
    _InLanguage<MaterialLocalizations>(
      GlobalMaterialLocalizations.delegate,
      DefaultMaterialLocalizations.delegate,
    );

/// Flutter's widgets words in the app's language (its reading direction: right to left in Arabic or Hebrew), from
/// the translations material_ui carries.
final LocalizationsDelegate<WidgetsLocalizations> neumorphicWidgetsWords =
    GlobalMaterialLocalizations.delegates
        .whereType<LocalizationsDelegate<WidgetsLocalizations>>()
        .first;

/// Cupertino's words in the app's language where cupertino_ui has it, English elsewhere.
const LocalizationsDelegate<CupertinoLocalizations> neumorphicCupertinoWords =
    _InLanguage<CupertinoLocalizations>(
      GlobalCupertinoLocalizations.delegate,
      DefaultCupertinoLocalizations.delegate,
    );

/// [translated]'s words for a locale it supports, else [english]'s in English.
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
