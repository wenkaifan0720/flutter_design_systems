/// The numbers of the weeks in a calendar.
library;

import 'package:ui_core/ui_core.dart';

/// Whether the number of each week stands beside it: as the app says in [show],
/// else where weeks that begin on Monday are chosen.
bool minimalNumbersWeeks({
  required bool? show,
  required RawCalendarUnit unit,
  required int firstWeekday,
}) => show ?? unit == RawCalendarUnit.week && firstWeekday == DateTime.monday;
