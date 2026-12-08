import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// Flutter's widgets localizations in ui_core's languages, read in the
/// direction of the app's language: [RawWidgetsLocalizations.widgetsDelegate].
@Deprecated(
  'Use RawWidgetsLocalizations.widgetsDelegate. This was deprecated in retro_desktop_ui 5.0.0.',
)
const LocalizationsDelegate<Object?> retroDesktopWidgetsLocalizationsDelegate =
    RawWidgetsLocalizations.widgetsDelegate;
