/// Gloss's own strings.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts that Gloss words itself. In another language they are those of
/// ui_core's `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [GlossLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<GlossLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends GlossLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get chooseFilesLabel => 'Browse';
/// }
/// ```
@immutable
class GlossLocalizations {
  /// English.
  const GlossLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  GlossLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final GlossLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static GlossLocalizations? _translation(Locale locale) {
    if (RawTranslations.forLocale(locale, const {}).isEnglish) return null;
    return _GlossLocalizationsShared(RawWidgetsLocalizations.forLocale(locale));
  }

  /// The app's [GlossLocalizations], or else Gloss's own in the language at
  /// [context].
  static GlossLocalizations of(BuildContext context) =>
      Localizations.of<GlossLocalizations>(context, GlossLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const GlossLocalizations()
          : _GlossLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The button of a [GlossFileDrop] without a label of its own ("Choose
  /// files").
  String get chooseFilesLabel =>
      _translated?.chooseFilesLabel ?? 'Choose files';
}

// Gloss's texts in another language when the app gives none: ui_core's.
class _GlossLocalizationsShared extends GlossLocalizations {
  const _GlossLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get chooseFilesLabel => _shared.chooseFilesButtonLabel;
}
