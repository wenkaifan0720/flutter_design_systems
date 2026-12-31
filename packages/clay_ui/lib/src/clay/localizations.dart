/// The few texts of Claymorphism's components with wording of their own.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts of Claymorphism's components with wording of their own in
/// English, such as "Choose files". In another language they are those of
/// ui_core's `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [ClayLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<ClayLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends ClayLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get chooseFilesLabel => 'Browse';
/// }
/// ```
@immutable
class ClayLocalizations {
  /// For a class that extends it.
  const ClayLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  ClayLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final ClayLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static ClayLocalizations? _translation(Locale locale) {
    if (RawTranslations.forLocale(locale, const {}).isEnglish) return null;
    return _ClayLocalizationsShared(RawWidgetsLocalizations.forLocale(locale));
  }

  /// The texts at [context].
  static ClayLocalizations of(BuildContext context) =>
      Localizations.of<ClayLocalizations>(context, ClayLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const ClayLocalizations()
          : _ClayLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The button of a [ClayFileDrop] without a label of its own ("Choose
  /// files").
  String get chooseFilesLabel =>
      _translated?.chooseFilesLabel ?? 'Choose files';

  /// The text "New", for a button that makes something; no component shows it.
  @Deprecated(
    'No component shows it. '
    'This was deprecated in clay_ui 5.11.0 and goes in 6.0.',
  )
  String get newActionLabel => _translated?.newActionLabel ?? 'New';

  /// The name of the button for [page], of [count], in a [ClayPagination].
  String pageLabel(int page, int count) =>
      _translated?.pageLabel(page, count) ??
      'Page ${const DefaultRawWidgetsLocalizations().formatDecimal(page)}';

  /// The place in a series of steps, from 1: "Step 2 of 4".
  String stepOf(int step, int count) =>
      _translated?.stepOf(step, count) ?? 'Step $step of $count';

  /// The number on a badge, for a screen reader ("3 new").
  String newCount(int count) =>
      _translated?.newCount(count) ??
      '${const DefaultRawWidgetsLocalizations().formatDecimal(count)} new';
}

// Clay's texts in another language when the app gives none: ui_core's.
class _ClayLocalizationsShared extends ClayLocalizations {
  const _ClayLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get chooseFilesLabel => _shared.chooseFilesButtonLabel;

  @override
  String get newActionLabel => _shared.createButtonLabel;

  @override
  String pageLabel(int page, int count) => _shared.positionLabel(page, count);

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String newCount(int count) => _shared.newCountLabel(count);
}
