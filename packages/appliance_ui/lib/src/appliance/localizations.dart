/// The texts of Appliance's components that ui_core's `RawWidgetsLocalizations`
/// doesn't have.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';

/// The few texts that Appliance words its own way in English, mostly for a
/// screen reader. In another language they are nearly all those of ui_core's
/// `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [ApplianceLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<ApplianceLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends ApplianceLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get chooseFileLabel => 'Browse';
/// }
/// ```
@immutable
class ApplianceLocalizations {
  /// The texts in English.
  const ApplianceLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  ApplianceLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final ApplianceLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static ApplianceLocalizations? _translation(Locale locale) {
    final own = RawTranslations.forLocale(locale, applianceTexts);
    if (own.isEnglish) return null;
    return _ApplianceLocalizationsShared(
      RawWidgetsLocalizations.forLocale(locale),
      own,
    );
  }

  /// The texts for the language at [context]: those that your app gives, or else
  /// Appliance's.
  static ApplianceLocalizations of(BuildContext context) =>
      Localizations.of<ApplianceLocalizations>(
        context,
        ApplianceLocalizations,
      ) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const ApplianceLocalizations()
          : _ApplianceLocalizationsShared(
              RawWidgetsLocalizations.of(context),
              RawTranslations.of(context, applianceTexts),
            ));

  /// The label of the button of a file drop: "Choose a file".
  String get chooseFileLabel => _translated?.chooseFileLabel ?? 'Choose a file';

  /// The label of a password field: "Password".
  String get passwordLabel => _translated?.passwordLabel ?? 'Password';

  /// The name of a breadcrumb for a screen reader: "Breadcrumb".
  String get breadcrumbLabel => _translated?.breadcrumbLabel ?? 'Breadcrumb';

  /// The name of a pagination for a screen reader: "Pages".
  String get paginationLabel => _translated?.paginationLabel ?? 'Pages';

  /// The name of the checkbox that selects all rows of a page: "Select every
  /// row on the page".
  String get selectPageLabel =>
      _translated?.selectPageLabel ?? 'Select every row on the page';

  /// The name of a row's checkbox: "Select row", or "Select Basil" with the
  /// name of the [row].
  String selectRowLabel(String? row) =>
      _translated?.selectRowLabel(row) ??
      (row == null ? 'Select row' : 'Select $row');

  /// The text below the sum in a donut chart: "Total".
  String get totalLabel => _translated?.totalLabel ?? 'Total';

  /// The name of a button that changes the time: "More hours" or "Fewer hours".
  String stepLabel(String what, {required bool up}) =>
      _translated?.stepLabel(what, up: up) ?? '${up ? 'More' : 'Fewer'} $what';

  /// The place in a series of steps, from 1: "Step 2 of 4".
  String stepOf(int step, int count) =>
      _translated?.stepOf(step, count) ?? 'Step $step of $count';

  /// The place of a page, from 1: "Page 2 of 4".
  String pageOf(int page, int count) =>
      _translated?.pageOf(page, count) ?? 'Page $page of $count';

  /// The state of a timeline entry that is done: "done".
  String get doneLabel => _translated?.doneLabel ?? 'done';

  /// The state of the current timeline entry: "under way".
  String get underWayLabel => _translated?.underWayLabel ?? 'under way';

  /// The state of a timeline entry that is still to come: "to come".
  String get toComeLabel => _translated?.toComeLabel ?? 'to come';
}

// Appliance's texts in another language when the app gives none: ui_core's
// where it has them, or else Appliance's own.
class _ApplianceLocalizationsShared extends ApplianceLocalizations {
  const _ApplianceLocalizationsShared(this._shared, this._own);

  final RawWidgetsLocalizations _shared;
  final RawTranslations _own;

  @override
  String get chooseFileLabel => _shared.chooseFileButtonLabel;

  @override
  String get breadcrumbLabel => _shared.breadcrumbLabel;

  @override
  String get paginationLabel => _shared.paginationLabel;

  @override
  String get totalLabel => _shared.totalLabel;

  @override
  String get doneLabel => _shared.workStateLabel(RawWorkState.done);

  @override
  String get toComeLabel => _shared.upcomingStepLabel;

  @override
  String get underWayLabel => _shared.currentStepLabel;

  @override
  String get passwordLabel => _own.text('passwordLabel', super.passwordLabel);

  @override
  String selectRowLabel(String? row) =>
      row == null ? _shared.selectRowLabel : _shared.selectForLabel(row);

  @override
  String stepLabel(String what, {required bool up}) =>
      up ? _shared.increaseForLabel(what) : _shared.decreaseForLabel(what);

  @override
  String get selectPageLabel => _shared.selectAllButtonLabel;

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String pageOf(int page, int count) => _shared.positionLabel(page, count);
}
