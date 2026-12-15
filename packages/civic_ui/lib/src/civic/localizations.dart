/// Civic's own words, the few that ui_core's RawWidgetsLocalizations has no
/// entry for. English by default; an app in another language gives its own
/// through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/bidi.dart';

/// The strings Civic's parts speak that the platform does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<CivicLocalizations>`
/// in its `localizationsDelegates`. With none, Civic speaks English, and in
/// another language says ui_core's words for what ui_core has a word for: a
/// page's and a step's place (2 von 4, Schritt 2 von 5 in German), and the
/// list separator between an avatar group's names.
///
/// ```dart
/// Text(CivicLocalizations.of(context).pictureMissingLabel)
/// ```
@immutable
class CivicLocalizations {
  /// English.
  const CivicLocalizations();

  /// The app's [CivicLocalizations] for [context]'s locale, else English,
  /// with ui_core's words where it has them in another language.
  static CivicLocalizations of(BuildContext context) =>
      Localizations.of<CivicLocalizations>(context, CivicLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const CivicLocalizations()
          : _CivicLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// What an image says when its picture cannot load (English: Picture not
  /// available).
  String get pictureMissingLabel => 'Picture not available';

  /// What a screen reader hears on a reorderable row's grip (English: Drag,
  /// or press Alt with the up or down arrow, to move it).
  String get reorderGripHint =>
      'Drag, or press Alt with the up or down arrow, to move it';

  /// A text area's count under it, [left] of [maxLength] characters left
  /// (English: You can enter up to 500 characters, You have 1 character
  /// remaining, You have 3 characters too many).
  String characterCount(int left, int maxLength) {
    String chars(int n) => n == 1
        ? '${civicIsolate('1')} character'
        : '${civicIsolate('$n')} characters';
    if (left == maxLength) return 'You can enter up to ${chars(maxLength)}';
    if (left >= 0) return 'You have ${chars(left)} remaining';
    return 'You have ${chars(-left)} too many';
  }

  /// A colour picker's field for a hex code (English: Hex code).
  String get hexCodeLabel => 'Hex code';

  /// An accordion's link over its sections while any is shut (English: Show
  /// all sections).
  String get showAllSectionsLabel => 'Show all sections';

  /// An accordion's link over its sections while all are open (English:
  /// Hide all sections).
  String get hideAllSectionsLabel => 'Hide all sections';

  /// Which page a row of page dots shows, counted from 1 (English: Page 2 of
  /// 4).
  String pageOf(int page, int count) => 'Page $page of $count';

  /// Where a step indicator is, counted from 1 (English: Step 2 of 5).
  String stepOf(int step, int count) => 'Step $step of $count';

  /// An avatar group's names: the [shown] ones and how many [others] it
  /// leaves out (English: Ana, Ben and Cem; Ana, Ben and 3 others).
  String avatarsLabel(List<String> shown, int others) {
    if (others == 0) {
      if (shown.length < 2) return shown.join();
      return '${shown.sublist(0, shown.length - 1).join(', ')} and '
          '${shown.last}';
    }
    final rest = others == 1 ? '1 other' : '$others others';
    return '${shown.join(', ')} and $rest';
  }
}

// Civic's words in another language when the app gives none: ui_core's
// where it has the word, English where it has none.
class _CivicLocalizationsShared extends CivicLocalizations {
  const _CivicLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String pageOf(int page, int count) => _shared.positionLabel(page, count);

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String avatarsLabel(List<String> shown, int others) => others == 0
      ? shown.join(_shared.listSeparator)
      : super.avatarsLabel(shown, others);
}
