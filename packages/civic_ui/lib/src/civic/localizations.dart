/// Civic's own words, the few that neither ui_core's RawWidgetsLocalizations
/// nor Material's words have an entry for. English by default; an app in
/// another language gives its own through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';

import 'parts/bidi.dart';

/// The strings Civic's parts speak that the platform does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<CivicLocalizations>`
/// in its `localizationsDelegates`; with none, Civic speaks English.
///
/// ```dart
/// Text(CivicLocalizations.of(context).pictureMissingLabel)
/// ```
@immutable
class CivicLocalizations {
  /// English.
  const CivicLocalizations();

  /// The app's [CivicLocalizations] for [context]'s locale, else English.
  static CivicLocalizations of(BuildContext context) =>
      Localizations.of<CivicLocalizations>(context, CivicLocalizations) ??
      const CivicLocalizations();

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
}
