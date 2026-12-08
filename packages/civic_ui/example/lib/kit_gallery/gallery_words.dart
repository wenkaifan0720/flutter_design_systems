import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The gallery's words, as an ordinary app gives them: ui_core's in its 30
/// languages, so a device in one of them hears the parts' shared words
/// (Back, Close, Cancel) in it. [CivicApp] adds Flutter's widget words in the
/// language's reading direction, so Arabic lays out from the right.
const List<LocalizationsDelegate<Object?>> galleryDelegates = [
  RawWidgetsLocalizations.delegate,
];
