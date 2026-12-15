/// Clay's own words, the few that ui_core's RawWidgetsLocalizations has no
/// entry for. English by default; an app in another language gives its own
/// through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The strings Clay's parts speak that the platform does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<ClayLocalizations>`
/// in its `localizationsDelegates`. With none, Clay speaks English, and in
/// another language says ui_core's words for what ui_core has a word for: a
/// page's and a step's place (3 von 12, Schritt 2 von 4 in German).
///
/// ```dart
/// Text(ClayLocalizations.of(context).chooseFilesLabel)
/// ```
@immutable
class ClayLocalizations {
  /// English.
  const ClayLocalizations();

  /// The app's [ClayLocalizations] for [context]'s locale, else English,
  /// with ui_core's words where it has them in another language.
  static ClayLocalizations of(BuildContext context) =>
      Localizations.of<ClayLocalizations>(context, ClayLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const ClayLocalizations()
          : _ClayLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// A file tray's key that opens the platform's picker (English: Choose
  /// files).
  String get chooseFilesLabel => 'Choose files';

  /// An app shell's act when the app gives it no words (English: New).
  String get newActionLabel => 'New';

  /// A pagination's key for [page] of [count] (English: Page 3).
  String pageLabel(int page, int count) =>
      'Page ${const DefaultRawWidgetsLocalizations().formatDecimal(page)}';

  /// Where a step progress is, counted from 1 (English: Step 2 of 4).
  String stepOf(int step, int count) => 'Step $step of $count';

  /// What a badge's [count] says (English: 3 new).
  String newCount(int count) =>
      '${const DefaultRawWidgetsLocalizations().formatDecimal(count)} new';
}

// Clay's words in another language when the app gives none: ui_core's where
// it has the word, English where it has none.
class _ClayLocalizationsShared extends ClayLocalizations {
  const _ClayLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String pageLabel(int page, int count) => _shared.positionLabel(page, count);

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  // ui_core has no word for it: English, in the reader's digits.
  @override
  String newCount(int count) => '${_shared.formatDecimal(count)} new';
}
