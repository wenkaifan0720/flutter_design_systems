import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// Flutter's widgets localizations in ui_core's languages, read in the
/// direction of the app's language: ui_core's
/// [RawWidgetsLocalizations.widgetsDelegate], which `NeumorphicApp` gives
/// after the app's own delegates.
@Deprecated(
  'Use RawWidgetsLocalizations.widgetsDelegate. This was deprecated in neumorphism_ui 5.0.0.',
)
final LocalizationsDelegate<WidgetsLocalizations>
neumorphicWidgetsLocalizationsDelegate =
    RawWidgetsLocalizations.widgetsDelegate;
