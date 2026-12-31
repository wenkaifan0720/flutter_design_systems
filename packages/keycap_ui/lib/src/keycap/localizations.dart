/// The few texts of Keycap's components with wording of their own.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts of Keycap's components with wording of their own in English,
/// such as "Choose a file". In another language they are those of ui_core's
/// `RawWidgetsLocalizations`.
///
/// To change them, extend this class and load it with a
/// `LocalizationsDelegate` of your own.
///
/// ```dart
/// Text(KeycapLocalizations.of(context).chooseFileLabel)
/// ```
@immutable
class KeycapLocalizations {
  /// For a class that extends it.
  const KeycapLocalizations();

  /// The texts at [context].
  static KeycapLocalizations of(BuildContext context) =>
      Localizations.of<KeycapLocalizations>(context, KeycapLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const KeycapLocalizations()
          : _KeycapLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The state of a timeline entry that is done: "done".
  String get doneLabel => 'done';

  /// The state of the current timeline entry: "under way".
  String get underWayLabel => 'under way';

  /// The state of a timeline entry that is still to come: "to come".
  String get toComeLabel => 'to come';

  /// The label of the button of a file drop: "Choose a file".
  String get chooseFileLabel => 'Choose a file';

  /// The name of a row's checkbox: "Select row", or "Select Basil" with the
  /// name of the [row].
  String? selectRowLabel(String? row) =>
      row == null ? 'Select row' : 'Select $row';
}

// Keycap's texts in another language when the app gives none: ui_core's.
class _KeycapLocalizationsShared extends KeycapLocalizations {
  const _KeycapLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get doneLabel => _shared.workStateLabel(RawWorkState.done);

  @override
  String get toComeLabel => _shared.upcomingStepLabel;

  @override
  String get underWayLabel => _shared.currentStepLabel;

  @override
  String get chooseFileLabel => _shared.chooseFileButtonLabel;

  @override
  String? selectRowLabel(String? row) =>
      row == null ? _shared.selectRowLabel : _shared.selectForLabel(row);
}
