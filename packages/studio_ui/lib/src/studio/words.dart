/// The labels Studio's own parts say beyond ui_core's ([RawWidgetsLocalizations]):
/// [StudioLocalizations], every count a real plural in the app's language.
library;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// What Studio's parts say on their own that ui_core's localizations do not hold:
/// the names and hints a part gives when its app passes none (a stepper's
/// keys, an empty list's line, a field's hint), and counts, each a real
/// plural (one row, two rows), never a number glued to a noun.
///
/// A part's own word, passed as a String, always wins; null takes the word
/// from here.
///
/// English ships ([DefaultStudioLocalizations]). An app in another language
/// extends it, labels each count in its language's plural forms (one, few,
/// many, other as the language has them), and adds a delegate that loads
/// its subclass, as it does for `WidgetsLocalizations`. With none installed
/// the parts speak English.
///
/// ```dart
/// Text(StudioLocalizations.of(context).rowCount(rows.length))
/// ```
abstract class StudioLocalizations {
  /// Const constructor, for subclasses.
  const StudioLocalizations();

  /// The labels in force at [context]: the app's installed delegate's, else
  /// English, with ui_core's words in another language for the labels that
  /// it has (a carousel's keys, a sheet's cancel, a step's place, an empty
  /// search, a select-all box, a split view's grip, the date pickers' hints).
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

  /// Loads Studio's English labels for any locale, so the parts never go
  /// without labels; an app in another language adds its own delegate
  /// before it.
  static const LocalizationsDelegate<StudioLocalizations> delegate =
      _StudioLocalizationsDelegate();

  /// How many rows a table holds after its filter: "1 row", "12 rows".
  String rowCount(int count);

  /// A stepper's take-away key (`StudioStepper.decreaseLabel`): "Fewer".
  String get stepperDecreaseLabel;

  /// A stepper's add key (`StudioStepper.increaseLabel`): "More".
  String get stepperIncreaseLabel;

  /// A combobox's list when nothing matches its text
  /// (`StudioCombobox.emptyText`): "Nothing matches".
  String get comboboxEmptyLabel;

  /// A data table with no rows (`StudioDataTable.emptyText`): "Nothing to
  /// show".
  String get dataTableEmptyLabel;

  /// A data table's lamp that chooses every row on the page: "Choose the
  /// page".
  String get dataTableSelectPageLabel;

  /// A split view's grip (`StudioSplitView.semanticLabel`): "Resize the
  /// panes".
  String get splitViewGripLabel;

  /// A date field while empty (`StudioDatePicker.hintText`): "Choose a
  /// day".
  String get datePickerHintText;

  /// A date range field while empty (`StudioDateRangePicker.hintText`):
  /// "Choose the days".
  String get dateRangePickerHintText;

  /// A file tray's chooser key (`StudioFileDrop.chooseLabel`): "Choose a
  /// file".
  String get fileDropChooseLabel;

  /// The command palette's search while empty
  /// (`StudioCommandPalette.hint`): "Type a command or search".
  String get commandPaletteHintText;

  /// The command palette's list when nothing matches
  /// (`StudioCommandPalette.emptyText`): "No commands match".
  String get commandPaletteEmptyLabel;

  /// What a screen reader calls a pagination's readout
  /// (`StudioPagination.semanticLabel`): "Page".
  String get paginationLabel;

  /// A carousel's key back a slide.
  String get previousSlideLabel => 'Previous slide';

  /// A carousel's key on a slide.
  String get nextSlideLabel => 'Next slide';

  /// A timeline entry that is done, read aloud.
  String get doneLabel => 'Done';

  /// A badge with no count, read aloud.
  String get newLabel => 'New';

  /// A scaffold's action key with no label of its own.
  String get newActionLabel => 'New';

  /// An action sheet's cancel, when the app gives none.
  String get cancelLabel => 'Cancel';

  /// Where a step progress stands, read aloud: "Step 2 of 4".
  String stepOf(int step, int count) => 'Step $step of $count';
}

/// Studio's labels in English.
class DefaultStudioLocalizations extends StudioLocalizations {
  /// English.
  const DefaultStudioLocalizations();

  @override
  String rowCount(int count) => count == 1 ? '1 row' : '$count rows';

  @override
  String get stepperDecreaseLabel => 'Fewer';

  @override
  String get stepperIncreaseLabel => 'More';

  @override
  String get comboboxEmptyLabel => 'Nothing matches';

  @override
  String get dataTableEmptyLabel => 'Nothing to show';

  @override
  String get dataTableSelectPageLabel => 'Choose the page';

  @override
  String get splitViewGripLabel => 'Resize the panes';

  @override
  String get datePickerHintText => 'Choose a day';

  @override
  String get dateRangePickerHintText => 'Choose the days';

  @override
  String get fileDropChooseLabel => 'Choose a file';

  @override
  String get commandPaletteHintText => 'Type a command or search';

  @override
  String get commandPaletteEmptyLabel => 'No commands match';

  @override
  String get paginationLabel => 'Page';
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

/// What [StudioLocalizations.delegate] loads: English, which
/// [StudioLocalizations.of] reads as no words of the app's.
class _BuiltInStudioLocalizations extends DefaultStudioLocalizations {
  const _BuiltInStudioLocalizations();
}

/// Studio's labels in another language when the app gives none: English, but
/// ui_core's words where it has them.
class _StudioLocalizationsShared extends DefaultStudioLocalizations {
  const _StudioLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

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
