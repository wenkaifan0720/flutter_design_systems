/// Appliance: a calm household device. Matte warm-white moulded plastic (a
/// warm grey in dark mode) in three depths under one light from the top, crisp
/// parting lines, one signal orange, lamps that say what is on, and
/// mechanical selectors: keys that latch, slide switches, a slide selector.
///
/// Install it once in the app's `builder:` ([ApplianceHost], or
/// [ApplianceTheme] with [ApplianceToaster]); pages stand in
/// [ApplianceScreen] or [ApplianceScaffold]; their content stands on
/// faceplates ([AppliancePanel], [ApplianceListGroup]).
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';

export 'src/appliance.dart';
