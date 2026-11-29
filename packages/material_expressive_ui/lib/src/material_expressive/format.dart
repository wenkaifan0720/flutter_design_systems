/// Expressive formatters for money, counts, dates, times and relative days.
/// Relative dates account for daylight saving changes, and times follow
/// the platform's 24-hour preference.
library;

import 'display_format.dart';

export 'display_format.dart' show DisplayFormat;

/// The [DisplayFormat] methods exposed by Material Expressive.
typedef ExpressiveFormat = DisplayFormat;
