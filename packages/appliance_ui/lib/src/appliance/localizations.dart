/// Appliance's own words, the few that ui_core's RawWidgetsLocalizations has
/// no entry for. English by default; an app in another language gives its
/// own through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The strings Appliance's parts speak that ui_core's
/// `RawWidgetsLocalizations` does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<ApplianceLocalizations>`
/// in its `localizationsDelegates`. With none, Appliance speaks English, and in
/// another language says ui_core's words for what ui_core has a word for: a
/// step's or a page's place (Schritt 2 von 5, 2 von 4 in German).
///
/// ```dart
/// Text(ApplianceLocalizations.of(context).totalLabel)
/// ```
@immutable
class ApplianceLocalizations {
  /// English.
  const ApplianceLocalizations();

  /// The app's [ApplianceLocalizations] for [context]'s locale, else English,
  /// with ui_core's words where it has them in another language.
  static ApplianceLocalizations of(BuildContext context) =>
      Localizations.of<ApplianceLocalizations>(
        context,
        ApplianceLocalizations,
      ) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const ApplianceLocalizations()
          : _ApplianceLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// A drop zone's key, when the app gives none (English: Choose a file).
  String get chooseFileLabel => 'Choose a file';

  /// A password field's label, when the app gives none (English: Password).
  String get passwordLabel => 'Password';

  /// What a screen reader calls a breadcrumb's path as a whole (English:
  /// Breadcrumb).
  String get breadcrumbLabel => 'Breadcrumb';

  /// What a screen reader calls a pagination's keys as a whole (English:
  /// Pages).
  String get paginationLabel => 'Pages';

  /// A data table's box that selects every row on the page (English: Select
  /// every row on the page).
  String get selectPageLabel => 'Select every row on the page';

  /// A data table row's box: [row] is the row's name, or null (English:
  /// Select row, Select Basil).
  String selectRowLabel(String? row) =>
      row == null ? 'Select row' : 'Select $row';

  /// What a donut chart's window reads under the whole (English: Total).
  String get totalLabel => 'Total';

  /// A time column's key that steps [what] up or down (English: More hours,
  /// Fewer hours).
  String stepLabel(String what, {required bool up}) =>
      '${up ? 'More' : 'Fewer'} $what';

  /// Where a step progress is, counted from 1 (English: Step 2 of 4).
  String stepOf(int step, int count) => 'Step $step of $count';

  /// Which page a row of page dots shows, counted from 1 (English: Page 2 of
  /// 4).
  String pageOf(int page, int count) => 'Page $page of $count';

  /// A timeline entry that is done (English: done).
  String get doneLabel => 'done';

  /// A timeline entry under way (English: under way).
  String get underWayLabel => 'under way';

  /// A timeline entry still to come (English: to come).
  String get toComeLabel => 'to come';
}

// Appliance's words in another language when the app gives none: ui_core's
// where it has the word, English where it has none.
class _ApplianceLocalizationsShared extends ApplianceLocalizations {
  const _ApplianceLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get selectPageLabel => _shared.selectAllButtonLabel;

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String pageOf(int page, int count) => _shared.positionLabel(page, count);
}
