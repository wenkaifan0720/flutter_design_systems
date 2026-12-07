import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

// The words of the Material and Cupertino libraries Gloss is built on, which
// GlossTheme gives its parts (a text field's menu, its spoken hints) when the
// app gives none of those libraries' own. Here they are English in any
// locale.

/// Material's words for any locale: English.
///
/// Typed as any delegate, so Gloss's API names no Material type.
@Deprecated(
  'GlossApp and GlossTheme install the Material localizations Gloss\'s parts need; an app\'s own Material widgets take '
  'GlobalMaterialLocalizations.delegate. This was deprecated in gloss_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<Object?> glossMaterialWords = _MaterialWords();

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
/// Typed as any delegate, so Gloss's API names no Cupertino type.
@Deprecated(
  'GlossApp and GlossTheme install the Cupertino localizations Gloss\'s parts need; an app\'s own Cupertino widgets take '
  'GlobalCupertinoLocalizations.delegate. This was deprecated in gloss_ui 4.1.0 and goes in 5.0.',
)
const LocalizationsDelegate<Object?> glossCupertinoWords = _CupertinoWords();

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
