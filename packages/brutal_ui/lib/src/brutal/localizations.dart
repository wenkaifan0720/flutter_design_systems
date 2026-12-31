/// The few texts that Brutalism words its own way.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts that Brutalism words its own way in English, such as "Select
/// the page". In another language they are those of ui_core's
/// `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [BrutalLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<BrutalLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends BrutalLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get chooseFileLabel => 'Browse';
/// }
/// ```
@immutable
class BrutalLocalizations {
  /// The texts in English.
  const BrutalLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  BrutalLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final BrutalLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static BrutalLocalizations? _translation(Locale locale) {
    if (RawTranslations.forLocale(locale, const {}).isEnglish) return null;
    return _BrutalLocalizationsShared(
      RawWidgetsLocalizations.forLocale(locale),
    );
  }

  /// The texts for the language at [context]: the app's, or else Brutalism's.
  static BrutalLocalizations of(BuildContext context) =>
      Localizations.of<BrutalLocalizations>(context, BrutalLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const BrutalLocalizations()
          : _BrutalLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The number of rows of a [BrutalDataTable], below its pages: "1 row", "2
  /// rows".
  String rowCount(int count) =>
      _translated?.rowCount(count) ?? (count == 1 ? '1 row' : '$count rows');

  /// The label of a [BrutalFileDrop] without one of its own: "Choose a file".
  String get chooseFileLabel => _translated?.chooseFileLabel ?? 'Choose a file';

  /// The name of the floating button in a [BrutalScaffold] without one of its
  /// own: "New".
  String get newActionTooltip => _translated?.newActionTooltip ?? 'New';

  /// The name of a [BrutalBreadcrumb] for a screen reader: "Breadcrumb".
  String get breadcrumbLabel => _translated?.breadcrumbLabel ?? 'Breadcrumb';

  /// The name of a [BrutalPagination] for a screen reader: "Pages".
  String get paginationLabel => _translated?.paginationLabel ?? 'Pages';

  /// The name of the checkbox in a [BrutalDataTable] that selects all rows of
  /// the page: "Select the page".
  String get selectPageLabel =>
      _translated?.selectPageLabel ?? 'Select the page';

  /// What a screen reader adds for a button that is busy: "busy".
  String get busyLabel => _translated?.busyLabel ?? 'busy';

  /// The position of a [BrutalStepProgress], counted from 1: "Step 2 of 4".
  String stepOf(int step, int count) =>
      _translated?.stepOf(step, count) ?? 'Step $step of $count';

  /// What a screen reader says for a step that is done: "done".
  String get doneLabel => _translated?.doneLabel ?? 'done';

  /// What a screen reader says for the current step: "current".
  String get currentLabel => _translated?.currentLabel ?? 'current';

  /// What a screen reader says for a step that isn't reached: "to come".
  String get toComeLabel => _translated?.toComeLabel ?? 'to come';

  /// The first and the last value of a [BrutalSparkline]: "from 3 to 9".
  String rangeLabel(String from, String to) =>
      _translated?.rangeLabel(from, to) ?? 'from $from to $to';

  /// The names of a [BrutalAvatarGroup] and how many [more] there are: "Ana,
  /// Ben and 3 more".
  String andMore(String names, int more) =>
      _translated?.andMore(names, more) ?? '$names and $more more';

  /// What stands after the label of a field that has to be filled in:
  /// "(required)".
  String get requiredLabel => _translated?.requiredLabel ?? '(required)';
}

// Brutalism's texts in another language when the app gives none: ui_core's.
class _BrutalLocalizationsShared extends BrutalLocalizations {
  const _BrutalLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get chooseFileLabel => _shared.chooseFileButtonLabel;

  @override
  String get newActionTooltip => _shared.createButtonLabel;

  @override
  String get breadcrumbLabel => _shared.breadcrumbLabel;

  @override
  String get paginationLabel => _shared.paginationLabel;

  @override
  String get doneLabel => _shared.workStateLabel(RawWorkState.done);

  @override
  String get toComeLabel => _shared.upcomingStepLabel;

  @override
  String get currentLabel => _shared.currentStepLabel;

  @override
  String get selectPageLabel => _shared.selectAllButtonLabel;

  @override
  String rowCount(int count) => _shared.rowCountLabel(count);

  @override
  String get busyLabel => _shared.loadingLabel;

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String andMore(String names, int more) =>
      '$names${_shared.listSeparator}+${_shared.formatDecimal(more)}';

  @override
  String rangeLabel(String from, String to) =>
      _shared.chartRangeLabel(from, to);

  @override
  String get requiredLabel => '(${_shared.requiredHint})';
}
