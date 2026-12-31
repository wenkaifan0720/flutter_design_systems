/// The few texts of Claymorphism's components with wording of their own.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts of Claymorphism's components with wording of their own in
/// English, such as "Choose files". In another language they are those of
/// ui_core's `RawWidgetsLocalizations`.
///
/// To change them, extend this class and load it with a
/// `LocalizationsDelegate` of your own.
///
/// ```dart
/// Text(ClayLocalizations.of(context).chooseFilesLabel)
/// ```
@immutable
class ClayLocalizations {
  /// For a class that extends it.
  const ClayLocalizations();

  /// The texts at [context].
  static ClayLocalizations of(BuildContext context) =>
      Localizations.of<ClayLocalizations>(context, ClayLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const ClayLocalizations()
          : _ClayLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The button of a [ClayFileDrop] without a label of its own ("Choose
  /// files").
  String get chooseFilesLabel => 'Choose files';

  /// The text "New", for a button that makes something; no component shows it.
  String get newActionLabel => 'New';

  /// The name of the button for [page], of [count], in a [ClayPagination].
  String pageLabel(int page, int count) =>
      'Page ${const DefaultRawWidgetsLocalizations().formatDecimal(page)}';

  /// The place in a series of steps, from 1: "Step 2 of 4".
  String stepOf(int step, int count) => 'Step $step of $count';

  /// The number on a badge, for a screen reader ("3 new").
  String newCount(int count) =>
      '${const DefaultRawWidgetsLocalizations().formatDecimal(count)} new';
}

// Clay's texts in another language when the app gives none: ui_core's.
class _ClayLocalizationsShared extends ClayLocalizations {
  const _ClayLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get chooseFilesLabel => _shared.chooseFilesButtonLabel;

  @override
  String get newActionLabel => _shared.createButtonLabel;

  @override
  String pageLabel(int page, int count) => _shared.positionLabel(page, count);

  @override
  String stepOf(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String newCount(int count) => _shared.newCountLabel(count);
}
