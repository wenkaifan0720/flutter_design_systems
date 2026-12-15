/// Brutal's own words, the few that ui_core's RawWidgetsLocalizations has no
/// entry for. English by default; an app in another language gives its own
/// through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The strings Brutal's parts speak that ui_core's `RawWidgetsLocalizations` does
/// not carry. Each counted message is given its count, so a language picks
/// its own plural form (English has two, Polish three, Arabic six).
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<BrutalLocalizations>`
/// in its `localizationsDelegates`. With none, Brutal speaks English, and in
/// another language says ui_core's words for what ui_core has a word for: a
/// step's place, a busy button, a sparkline's span and a required field's mark
/// (Schritt 2 von 4, Wird geladen, 3 bis 9, erforderlich in German).
///
/// ```dart
/// Text(BrutalLocalizations.of(context).rowCount(rows.length))
/// ```
@immutable
class BrutalLocalizations {
  /// English.
  const BrutalLocalizations();

  /// The app's [BrutalLocalizations] for [context]'s locale, else English,
  /// with ui_core's words where it has them in another language.
  static BrutalLocalizations of(BuildContext context) =>
      Localizations.of<BrutalLocalizations>(context, BrutalLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const BrutalLocalizations()
          : _BrutalLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// How many rows a data table holds after its filter, under its pages
  /// (English: 1 row, 2 rows).
  String rowCount(int count) => count == 1 ? '1 row' : '$count rows';

  /// A file drop's call to action, under its arrow, when the app gives none
  /// (English: Choose a file).
  String get chooseFileLabel => 'Choose a file';

  /// The shell's floating action's name, when the app gives none (English:
  /// New).
  String get newActionTooltip => 'New';

  /// What a screen reader calls a breadcrumb's path as a whole (English:
  /// Breadcrumb).
  String get breadcrumbLabel => 'Breadcrumb';

  /// What a screen reader calls a pagination's strip as a whole (English:
  /// Pages).
  String get paginationLabel => 'Pages';

  /// A data table's box that selects every row on the page (English: Select
  /// the page).
  String get selectPageLabel => 'Select the page';

  /// What a screen reader adds to a button that is busy (English: busy).
  String get busyLabel => 'busy';

  /// Where a step progress is, counted from 1 (English: Step 2 of 4).
  String stepOf(int step, int count) => 'Step $step of $count';

  /// A step or a timeline entry that is done (English: done).
  String get doneLabel => 'done';

  /// The step a step progress is on (English: current).
  String get currentLabel => 'current';

  /// A step still to come (English: to come).
  String get toComeLabel => 'to come';

  /// What a sparkline spans, from its first value to its last, both already
  /// written (English: from 3 to 9).
  String rangeLabel(String from, String to) => 'from $from to $to';

  /// An avatar group's [names], already joined, and the [more] it doesn't
  /// show (English: Ana, Ben and 3 more).
  String andMore(String names, int more) => '$names and $more more';

  /// The mark a required field's label carries (English: (required)).
  String get requiredLabel => '(required)';
}

// Brutal's words in another language when the app gives none: ui_core's
// where it has the word, English where it has none.
class _BrutalLocalizationsShared extends BrutalLocalizations {
  const _BrutalLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get selectPageLabel => _shared.selectAllButtonLabel;

  @override
  String get busyLabel => _shared.loadingLabel;

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String rangeLabel(String from, String to) =>
      _shared.chartRangeLabel(from, to);

  @override
  String get requiredLabel => '(${_shared.requiredHint})';
}
