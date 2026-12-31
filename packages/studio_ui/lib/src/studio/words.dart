/// [StudioLocalizations], the texts that Studio's components have themselves,
/// beyond those of ui_core.
library;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The texts of Studio's components that an app didn't give, as the names of
/// buttons and the texts of empty lists, in the 30 languages of
/// `RawWidgetsLocalizations`. A text given to a component comes first.
///
/// To change some of them and keep the others in the user's language, extend
/// [DefaultStudioLocalizations] with [DefaultStudioLocalizations.forLocale].
/// Load your class with a `LocalizationsDelegate<StudioLocalizations>` in the
/// app's `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends DefaultStudioLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get dataTableEmptyLabel => 'No files yet';
/// }
/// ```
abstract class StudioLocalizations {
  /// For classes that extend it.
  const StudioLocalizations() : _translated = null;

  const StudioLocalizations._(this._translated);

  // The texts in another language, for a subclass that changes some of them.
  final StudioLocalizations? _translated;

  /// The texts for [context]: those of the app's delegate, or else those of
  /// ui_core in the user's language.
  static StudioLocalizations of(BuildContext context) {
    final words = Localizations.of<StudioLocalizations>(
      context,
      StudioLocalizations,
    );
    if (words != null && words is! _BuiltInStudioLocalizations) return words;
    return (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
        ? const DefaultStudioLocalizations()
        : _StudioLocalizationsShared(RawWidgetsLocalizations.of(context));
  }

  /// Studio's own texts for [locale], the same that [of] gives without a
  /// delegate.
  static StudioLocalizations forLocale(Locale locale) =>
      RawTranslations.forLocale(locale, const {}).isEnglish
      ? const DefaultStudioLocalizations()
      : _StudioLocalizationsShared(RawWidgetsLocalizations.forLocale(locale));

  /// The delegate for Studio's own texts, for every language. Put your own
  /// delegate before it.
  static const LocalizationsDelegate<StudioLocalizations> delegate =
      _StudioLocalizationsDelegate();

  /// How many rows a table has: "1 row", "12 rows".
  String rowCount(int count);

  /// The name of the button for less in a `StudioStepper`: "Fewer".
  String get stepperDecreaseLabel;

  /// The name of the button for more in a `StudioStepper`: "More".
  String get stepperIncreaseLabel;

  /// The list of a `StudioCombobox` when nothing matches: "Nothing matches".
  String get comboboxEmptyLabel;

  /// An empty `StudioDataTable`: "Nothing to show".
  String get dataTableEmptyLabel;

  /// The name of the light in a data table that selects all rows of a page:
  /// "Choose the page".
  String get dataTableSelectPageLabel;

  /// The name of the handle of a `StudioSplitView`: "Resize the panes".
  String get splitViewGripLabel;

  /// An empty `StudioDatePicker`: "Choose a day".
  String get datePickerHintText;

  /// An empty `StudioDateRangePicker`: "Choose the days".
  String get dateRangePickerHintText;

  /// The button of a `StudioFileDrop`: "Choose a file".
  String get fileDropChooseLabel;

  /// The empty search field of a `StudioCommandPalette`: "Type a command or
  /// search".
  String get commandPaletteHintText;

  /// The list of a `StudioCommandPalette` when nothing matches: "No commands
  /// match".
  String get commandPaletteEmptyLabel;

  /// The name of a `StudioPagination` for a screen reader: "Page".
  String get paginationLabel;

  /// The button of a carousel for the previous slide.
  String get previousSlideLabel =>
      _translated?.previousSlideLabel ?? 'Previous slide';

  /// The button of a carousel for the next slide.
  String get nextSlideLabel => _translated?.nextSlideLabel ?? 'Next slide';

  /// What a screen reader says for a finished entry of a timeline.
  String get doneLabel => _translated?.doneLabel ?? 'Done';

  /// What a screen reader says for a badge without a number.
  String get newLabel => _translated?.newLabel ?? 'New';

  /// The button for a new item in a scaffold, when it has no label.
  String get newActionLabel => _translated?.newActionLabel ?? 'New';

  /// The button to cancel an action sheet.
  String get cancelLabel => _translated?.cancelLabel ?? 'Cancel';

  /// What a screen reader says for a step: "Step 2 of 4".
  String stepOf(int step, int count) =>
      _translated?.stepOf(step, count) ?? 'Step $step of $count';
}

/// Studio's texts in English.
class DefaultStudioLocalizations extends StudioLocalizations {
  /// The texts in English.
  const DefaultStudioLocalizations();

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  DefaultStudioLocalizations.forLocale(Locale locale)
    : super._(StudioLocalizations.forLocale(locale));

  @override
  String rowCount(int count) =>
      _translated?.rowCount(count) ?? (count == 1 ? '1 row' : '$count rows');

  @override
  String get stepperDecreaseLabel =>
      _translated?.stepperDecreaseLabel ?? 'Fewer';

  @override
  String get stepperIncreaseLabel =>
      _translated?.stepperIncreaseLabel ?? 'More';

  @override
  String get comboboxEmptyLabel =>
      _translated?.comboboxEmptyLabel ?? 'Nothing matches';

  @override
  String get dataTableEmptyLabel =>
      _translated?.dataTableEmptyLabel ?? 'Nothing to show';

  @override
  String get dataTableSelectPageLabel =>
      _translated?.dataTableSelectPageLabel ?? 'Choose the page';

  @override
  String get splitViewGripLabel =>
      _translated?.splitViewGripLabel ?? 'Resize the panes';

  @override
  String get datePickerHintText =>
      _translated?.datePickerHintText ?? 'Choose a day';

  @override
  String get dateRangePickerHintText =>
      _translated?.dateRangePickerHintText ?? 'Choose the days';

  @override
  String get fileDropChooseLabel =>
      _translated?.fileDropChooseLabel ?? 'Choose a file';

  @override
  String get commandPaletteHintText =>
      _translated?.commandPaletteHintText ?? 'Type a command or search';

  @override
  String get commandPaletteEmptyLabel =>
      _translated?.commandPaletteEmptyLabel ?? 'No commands match';

  @override
  String get paginationLabel => _translated?.paginationLabel ?? 'Page';
}

class _StudioLocalizationsDelegate
    extends LocalizationsDelegate<StudioLocalizations> {
  const _StudioLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<StudioLocalizations> load(Locale locale) =>
      SynchronousFuture<StudioLocalizations>(
        const _BuiltInStudioLocalizations(),
      );

  @override
  bool shouldReload(_StudioLocalizationsDelegate old) => false;
}

/// What [StudioLocalizations.delegate] loads: English texts, which
/// [StudioLocalizations.of] doesn't take for those of the app.
class _BuiltInStudioLocalizations extends DefaultStudioLocalizations {
  const _BuiltInStudioLocalizations();
}

/// The texts for another language when the app gives none: those of ui_core.
class _StudioLocalizationsShared extends DefaultStudioLocalizations {
  const _StudioLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get stepperDecreaseLabel => _shared.decreaseButtonLabel;

  @override
  String get stepperIncreaseLabel => _shared.increaseButtonLabel;

  @override
  String get dataTableEmptyLabel => _shared.noDataLabel;

  @override
  String get fileDropChooseLabel => _shared.chooseFileButtonLabel;

  @override
  String get commandPaletteHintText => _shared.commandPaletteHint;

  @override
  String get paginationLabel => _shared.paginationLabel;

  @override
  String get doneLabel => _shared.workStateLabel(RawWorkState.done);

  @override
  String get newLabel => _shared.newLabel;

  @override
  String get newActionLabel => _shared.createButtonLabel;

  @override
  String rowCount(int count) => _shared.rowCountLabel(count);

  @override
  String get comboboxEmptyLabel => _shared.noResultsLabel;

  @override
  String get dataTableSelectPageLabel => _shared.selectAllButtonLabel;

  @override
  String get splitViewGripLabel => _shared.splitViewHandleLabel;

  @override
  String get datePickerHintText => _shared.datePickerHelpText;

  @override
  String get dateRangePickerHintText => _shared.dateRangePickerHelpText;

  @override
  String get commandPaletteEmptyLabel => _shared.noResultsLabel;

  @override
  String get previousSlideLabel => _shared.previousPageTooltip;

  @override
  String get nextSlideLabel => _shared.nextPageTooltip;

  @override
  String get cancelLabel => _shared.cancelButtonLabel;

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);
}
