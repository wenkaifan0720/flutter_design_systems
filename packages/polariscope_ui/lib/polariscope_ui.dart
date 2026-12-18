/// Polariscope: Flutter controls moulded in clear plastic and seen between
/// polarisers. Stress shows as interference colours (the Michel-Levy chart):
/// moulding stress along every edge, and rings round every touch that relax
/// as it lifts. Night is the dark field, day the light field. An app imports
/// this library for every widget it draws.
///
/// ```dart
/// import 'package:polariscope_ui/polariscope_ui.dart';
///
/// void main() => runApp(
///   PolariscopeApp(
///     theme: PolariscopeThemeData.day(),
///     darkTheme: PolariscopeThemeData.night(),
///     home: const Home(),
///   ),
/// );
/// ```
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';

export 'src/app.dart'
    show PolariscopeApp, PolariscopeHost, PolariscopePageRoute;
export 'src/icons.dart'
    show
        PolariscopeIcon,
        PolariscopeIconData,
        PolariscopeIcons,
        polariscopeGlyphs;
export 'src/material/merge.dart'
    show PolariscopeMerge, PolariscopeMergeScope, PolariscopeMerges;
export 'src/material/program.dart' show PolariscopeMaterial, warmUpPolariscope;
export 'src/material/stress.dart' show PolariscopeLoad;
export 'src/material/surface.dart' show PolariscopePlastic;
export 'src/parts/actions.dart';
export 'src/parts/button.dart';
export 'src/parts/card.dart';
export 'src/parts/charts.dart';
export 'src/parts/choices.dart';
export 'src/parts/collections.dart' hide PolariscopeIconButtonSmall;
export 'src/parts/data.dart';
export 'src/parts/dates.dart';
export 'src/parts/dialog.dart';
export 'src/parts/editing.dart';
export 'src/parts/entries.dart';
export 'src/parts/feedback.dart';
export 'src/parts/field.dart'
    hide FieldWindow, kFieldNotchRoom, kFieldWindowRim;
export 'src/parts/fields.dart';
export 'src/parts/groups.dart' hide iconRoom;
export 'src/parts/inputs.dart';
export 'src/parts/lists.dart';
export 'src/parts/menus.dart';
export 'src/parts/navigation.dart';
export 'src/parts/overlays.dart';
export 'src/parts/pickers.dart';
export 'src/parts/slider.dart';
export 'src/parts/toast.dart';
export 'src/theme/bands.dart';
export 'src/theme/colors.dart';
export 'src/theme/dye.dart' show PolariscopeDye;
export 'src/theme/effects.dart';
export 'src/theme/fonts.dart';
export 'src/theme/theme.dart';
