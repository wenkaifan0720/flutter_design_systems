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
/// For your own, extend this class and give it to the app with a
/// `LocalizationsDelegate<ApplianceLocalizations>` in
/// `localizationsDelegates`.
///
/// ```dart
/// Text(ApplianceLocalizations.of(context).totalLabel)
/// ```
@immutable
class ApplianceLocalizations {
  /// The texts in English.
  const ApplianceLocalizations();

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
  String get chooseFileLabel => 'Choose a file';

  /// The label of a password field: "Password".
  String get passwordLabel => 'Password';

  /// The name of a breadcrumb for a screen reader: "Breadcrumb".
  String get breadcrumbLabel => 'Breadcrumb';

  /// The name of a pagination for a screen reader: "Pages".
  String get paginationLabel => 'Pages';

  /// The name of the checkbox that selects all rows of a page: "Select every
  /// row on the page".
  String get selectPageLabel => 'Select every row on the page';

  /// The name of a row's checkbox: "Select row", or "Select Basil" with the
  /// name of the [row].
  String selectRowLabel(String? row) =>
      row == null ? 'Select row' : 'Select $row';

  /// The text below the sum in a donut chart: "Total".
  String get totalLabel => 'Total';

  /// The name of a button that changes the time: "More hours" or "Fewer hours".
  String stepLabel(String what, {required bool up}) =>
      '${up ? 'More' : 'Fewer'} $what';

  /// The place in a series of steps, from 1: "Step 2 of 4".
  String stepOf(int step, int count) => 'Step $step of $count';

  /// The place of a page, from 1: "Page 2 of 4".
  String pageOf(int page, int count) => 'Page $page of $count';

  /// The state of a timeline entry that is done: "done".
  String get doneLabel => 'done';

  /// The state of the current timeline entry: "under way".
  String get underWayLabel => 'under way';

  /// The state of a timeline entry that is still to come: "to come".
  String get toComeLabel => 'to come';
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
