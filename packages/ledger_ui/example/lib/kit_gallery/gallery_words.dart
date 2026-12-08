import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The gallery's words, as an ordinary app gives them: ui_core's in its 30
/// languages, so a device in one of them hears the parts' shared words
/// (Cancel, Close, Today) in it, and Flutter's widgets words in the same
/// languages (Hebrew's direction among them).
const List<LocalizationsDelegate<Object?>> galleryDelegates =
    RawWidgetsLocalizations.delegates;
