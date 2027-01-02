/// Flutter components after the desktops of the early 2000s.
library;

export 'package:flutter/services.dart'
    show TextCapitalization, TextInputAction, TextInputType;
export 'package:flutter/widgets.dart';
export 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawButtonRole,
        RawTapTargetScope,
        RawTapTargets,
        RawWidgetsLocalizations;

export 'src/app.dart';
export 'src/page_route.dart';
export 'src/paint/canvas.dart' hide RenderMacOsXPaint, macOsXToPixels;
export 'src/paint/gel.dart' hide MacOsXMesh;
export 'src/paint/gels.dart';
export 'src/paint/ground.dart' show MacOsXGround;
export 'src/parts/app_bar.dart';
export 'src/parts/avatar.dart';
export 'src/parts/bar_chart.dart';
export 'src/parts/bottom_bar.dart';
export 'src/parts/bottom_sheet.dart';
export 'src/parts/button.dart' show MacOsXButton;
export 'src/parts/calendar.dart';
export 'src/parts/card.dart' hide MacOsXRowLines;
export 'src/parts/chat_bubble.dart';
export 'src/parts/chip.dart';
export 'src/parts/choices.dart';
export 'src/parts/date_field.dart';
export 'src/parts/defaults.dart' show MacOsXDefaults;
export 'src/parts/dialog.dart';
export 'src/parts/disclosure.dart';
export 'src/parts/divider.dart';
export 'src/parts/drawer.dart' show MacOsXDrawer;
export 'src/parts/field.dart';
export 'src/parts/icon.dart';
export 'src/parts/icon_button.dart';
export 'src/parts/link.dart';
export 'src/parts/list.dart';
export 'src/parts/list_tile.dart';
export 'src/parts/menu.dart';
export 'src/parts/navigation_bar.dart';
export 'src/parts/number_field.dart';
export 'src/parts/progress.dart';
export 'src/parts/scroll_bar.dart' hide MacOsXScrollFrame;
export 'src/parts/scroll_behavior.dart';
export 'src/parts/search_field.dart';
export 'src/parts/section_header.dart';
export 'src/parts/segmented_control.dart';
export 'src/parts/select.dart' hide MacOsXPopUpFace;
export 'src/parts/sheet.dart' show showMacOsXSheet;
export 'src/parts/skeleton.dart';
export 'src/parts/slider.dart';
export 'src/parts/status_view.dart';
export 'src/parts/step_progress.dart';
export 'src/parts/switch.dart';
export 'src/parts/table.dart';
export 'src/parts/tabs.dart';
export 'src/parts/text_field.dart' show MacOsXTextField;
export 'src/parts/toast.dart';
export 'src/parts/toolbar.dart';
export 'src/parts/tooltip.dart';
export 'src/parts/window.dart' show MacOsXWindow;
export 'src/parts/work_mark.dart';
export 'src/theme/colors.dart';
export 'src/theme/fonts.dart';
export 'src/theme/style.dart';
export 'src/theme/text_theme.dart';
export 'src/theme/theme.dart';
