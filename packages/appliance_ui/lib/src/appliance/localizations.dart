/// Appliance's own words, the few that ui_core's RawWidgetsLocalizations has
/// no entry for. English by default; an app in another language gives its
/// own through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';

/// The strings Appliance's parts speak that ui_core's
/// `RawWidgetsLocalizations` does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<ApplianceLocalizations>`
/// in its `localizationsDelegates`; with none, Appliance speaks English.
///
/// ```dart
/// Text(ApplianceLocalizations.of(context).totalLabel)
/// ```
@immutable
class ApplianceLocalizations {
  /// English.
  const ApplianceLocalizations();

  /// The app's [ApplianceLocalizations] for [context]'s locale, else English.
  static ApplianceLocalizations of(BuildContext context) =>
      Localizations.of<ApplianceLocalizations>(
        context,
        ApplianceLocalizations,
      ) ??
      const ApplianceLocalizations();

  /// A drop zone's key, when the app gives none (English: Choose a file).
  String get chooseFileLabel => 'Choose a file';

  /// A password field's label, when the app gives none (English: Password).
  String get passwordLabel => 'Password';

  /// What a screen reader calls a breadcrumb's path as a whole (English:
  /// Breadcrumb).
  String get breadcrumbLabel => 'Breadcrumb';

  /// What a screen reader calls a pagination's keys as a whole (English:
  /// Pages).
  String get paginationLabel => 'Pages';

  /// A data table's box that selects every row on the page (English: Select
  /// every row on the page).
  String get selectPageLabel => 'Select every row on the page';

  /// A data table row's box: [row] is the row's name, or null (English:
  /// Select row, Select Basil).
  String selectRowLabel(String? row) =>
      row == null ? 'Select row' : 'Select $row';

  /// What a donut chart's window reads under the whole (English: Total).
  String get totalLabel => 'Total';

  /// A time column's key that steps [what] up or down (English: More hours,
  /// Fewer hours).
  String stepLabel(String what, {required bool up}) =>
      '${up ? 'More' : 'Fewer'} $what';
}
