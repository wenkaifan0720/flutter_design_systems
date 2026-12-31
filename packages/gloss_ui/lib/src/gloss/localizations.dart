/// Gloss's own strings.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts that Gloss words itself. In another language they are those of
/// ui_core's `RawWidgetsLocalizations`. For your own, subclass it and add a
/// `LocalizationsDelegate<GlossLocalizations>` to the app's
/// `localizationsDelegates`.
///
/// ```dart
/// Text(GlossLocalizations.of(context).chooseFilesLabel)
/// ```
@immutable
class GlossLocalizations {
  /// English.
  const GlossLocalizations();

  /// The app's [GlossLocalizations], or else Gloss's own in the language at
  /// [context].
  static GlossLocalizations of(BuildContext context) =>
      Localizations.of<GlossLocalizations>(context, GlossLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const GlossLocalizations()
          : _GlossLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The button of a [GlossFileDrop] without a label of its own ("Choose
  /// files").
  String get chooseFilesLabel => 'Choose files';
}

// Gloss's texts in another language when the app gives none: ui_core's.
class _GlossLocalizationsShared extends GlossLocalizations {
  const _GlossLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get chooseFilesLabel => _shared.chooseFilesButtonLabel;
}
