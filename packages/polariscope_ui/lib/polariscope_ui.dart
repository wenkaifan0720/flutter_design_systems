/// Polariscope: a design system of clear plastic, in which bands of colour show
/// and move where it is pressed. An app imports this library for every widget
/// it draws.
///
/// ```dart
/// import 'package:polariscope_ui/polariscope_ui.dart';
///
/// void main() => runApp(
///   PolariscopeApp(
///     theme: PolariscopeThemeData.light(),
///     darkTheme: PolariscopeThemeData.dark(),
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
// ui_core's types a page gives the parts, so that it needs no other import.
export 'package:ui_core/ui_core.dart'
    show
        DefaultRawWidgetsLocalizations,
        RawBranchBackBehavior,
        RawButton,
        RawButtonRole,
        RawListController,
        RawOtpController,
        RawOverlayAnchor,
        RawPopoverSide,
        RawRadioGroupTraversal,
        RawSheetEdge,
        RawSliverList,
        RawTapTargetScope,
        RawTapTargets,
        RawToastController,
        RawWidgetsLocalizations;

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
export 'src/parts/contents.dart';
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
export 'src/theme/motion.dart';
export 'src/theme/style.dart';
export 'src/theme/theme.dart' hide polariscopePartTheme, polariscopeThemesFrom;
export 'src/parts/animated_rows.dart';
export 'src/parts/arriving_text.dart';
export 'src/parts/board.dart';
export 'src/parts/code_block.dart';
export 'src/parts/confirm.dart';
export 'src/parts/counter.dart';
export 'src/parts/follow_end.dart';
export 'src/parts/image_viewer.dart';
export 'src/parts/mentions.dart';
export 'src/parts/sound_bars.dart';
export 'src/parts/swap.dart';
export 'src/parts/work_mark.dart';
