import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Flutter's widget words in ui_core's thirty languages, each read in its
/// own direction: ui_core's [RawWidgetsLocalizations.widgetsDelegate], which
/// [RawWidgetsLocalizations.delegates] (and so ApplianceApp) already gives.
@Deprecated(
  "Use RawWidgetsLocalizations.widgetsDelegate, Flutter's widget words in "
  "ui_core's languages. This was deprecated in appliance_ui 5.0.0 and goes in 6.0.",
)
const LocalizationsDelegate<Object?> applianceWidgetsLocalizationsDelegate =
    RawWidgetsLocalizations.widgetsDelegate;
