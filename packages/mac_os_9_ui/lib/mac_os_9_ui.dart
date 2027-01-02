/// Flutter components after the desktops of the late 1990s.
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
export 'src/grid/canvas.dart' hide RenderMacOs9Paint;
export 'src/grid/device_box.dart' hide MacOs9DeviceUnits;
export 'src/grid/grid.dart';
export 'src/page_route.dart';
export 'src/parts/app_bar.dart';
export 'src/parts/avatar.dart' hide macOs9IconSizeOf;
export 'src/parts/bar_chart.dart';
export 'src/parts/bevel_button.dart' hide macOs9BevelFace;
export 'src/parts/button.dart' hide macOs9ButtonFace, macOs9RoundFocus;
export 'src/parts/calendar.dart';
export 'src/parts/card.dart';
export 'src/parts/chat_bubble.dart';
export 'src/parts/chip.dart';
export 'src/parts/choices.dart' hide macOs9BoxSizeOf, macOs9CheckboxFace;
export 'src/parts/combobox.dart';
export 'src/parts/date_field.dart';
export 'src/parts/defaults.dart' show MacOs9Defaults;
export 'src/parts/dialog.dart';
export 'src/parts/disclosure.dart';
export 'src/parts/divider.dart';
export 'src/parts/field.dart';
export 'src/parts/group_box.dart';
export 'src/parts/help_button.dart';
export 'src/parts/icon.dart';
export 'src/parts/icon_button.dart';
export 'src/parts/list.dart' hide macOs9ListFrame;
export 'src/parts/list_box.dart';
export 'src/parts/menu.dart';
export 'src/parts/navigation_bar.dart' hide MacOs9Badge;
export 'src/parts/number_field.dart';
export 'src/parts/progress.dart';
export 'src/parts/scaffold.dart';
export 'src/parts/scroll_bar.dart'
    hide MacOs9ScrollFrame, macOs9BarWidth, macOs9WithoutBars;
export 'src/parts/scroll_behavior.dart';
export 'src/parts/search_field.dart';
export 'src/parts/section_header.dart';
export 'src/parts/select.dart';
export 'src/parts/sheet.dart';
export 'src/parts/skeleton.dart';
export 'src/parts/slider.dart';
export 'src/parts/split_view.dart';
export 'src/parts/status_view.dart';
export 'src/parts/step_progress.dart';
export 'src/parts/switch.dart';
export 'src/parts/table.dart'
    show MacOs9Table, MacOs9TableColumn, MacOs9TreeController;
export 'src/parts/tabs.dart';
export 'src/parts/text_field.dart' show MacOs9TextField;
export 'src/parts/toast.dart';
export 'src/parts/tooltip.dart';
export 'src/parts/tree.dart';
export 'src/parts/window.dart';
export 'src/parts/work_mark.dart';
export 'src/theme/colors.dart';
export 'src/theme/fonts.dart' hide macOs9HasLetters, macOs9LetterSizeOf;
export 'src/theme/style.dart';
export 'src/theme/text_theme.dart';
export 'src/theme/theme.dart';
