import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoLocalizations,
        DefaultCupertinoLocalizations,
        GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show
        DefaultMaterialLocalizations,
        GlobalMaterialLocalizations,
        MaterialLocalizations;

// The words of the Material and Cupertino libraries Ledger is built on, which
// LedgerTheme gives its parts (a text field's menu, a sheet's spoken name)
// when the app gives none of those libraries' own: an app on Flutter's
// MaterialApp with flutter_localizations gives Flutter's types, never these.
// material_ui's and cupertino_ui's own translations for the locales they
// know, English for the rest.

/// Material's localized strings for any locale: material_ui's translation where it has
/// one, else English.
@Deprecated(
  "Removed in ledger_ui 5.0: LedgerApp and LedgerTheme install what Ledger's parts need; give your own Material or Cupertino widgets flutter_localizations' delegates. This was deprecated in ledger_ui 4.1.0.",
)
const LocalizationsDelegate<Object?> ledgerMaterialWords = _MaterialWords();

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

/// Cupertino's localized strings for any locale: cupertino_ui's translation where it has
/// one, else English. A text field's menu on iOS reads them.
@Deprecated(
  "Removed in ledger_ui 5.0: LedgerApp and LedgerTheme install what Ledger's parts need; give your own Material or Cupertino widgets flutter_localizations' delegates. This was deprecated in ledger_ui 4.1.0.",
)
const LocalizationsDelegate<Object?> ledgerCupertinoWords = _CupertinoWords();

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
