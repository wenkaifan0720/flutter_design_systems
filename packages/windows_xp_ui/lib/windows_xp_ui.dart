/// Flutter components after the friendly desktops of the early 2000s.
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
        RawTextField,
        RawTimeOfDay,
        RawWidgetsLocalizations;

export 'src/app.dart';
export 'src/grid/canvas.dart' hide RenderWinXpPaint;
export 'src/grid/device_box.dart' hide WinXpDeviceUnits;
export 'src/grid/grid.dart';
export 'src/grid/sign.dart';
export 'src/grid/surface.dart';
export 'src/page_route.dart';
export 'src/parts/access_text.dart' hide WinXpAccessWords;
export 'src/parts/avatar.dart';
export 'src/parts/bar_chart.dart';
export 'src/parts/button.dart';
export 'src/parts/calendar.dart' hide WinXpChoosingMonth;
export 'src/parts/card.dart' hide WinXpOnCard;
export 'src/parts/chat_bubble.dart';
export 'src/parts/chip.dart';
export 'src/parts/choices.dart';
export 'src/parts/combobox.dart';
export 'src/parts/date_field.dart';
export 'src/parts/defaults.dart' show WinXpDefaults;
export 'src/parts/dialog.dart';
export 'src/parts/divider.dart';
export 'src/parts/field.dart';
export 'src/parts/group_box.dart';
export 'src/parts/icon.dart';
export 'src/parts/icon_button.dart';
export 'src/parts/link.dart';
export 'src/parts/list.dart';
export 'src/parts/list_box.dart';
export 'src/parts/menu.dart'
    hide
        WinXpFieldMenu,
        WinXpMenuLetters,
        WinXpMenuLettersState,
        winXpClosing,
        winXpEntryWords,
        winXpShaded,
        winXpSubmenuDelay,
        winXpSubmenuRow;
export 'src/parts/number_field.dart';
export 'src/parts/progress.dart';
export 'src/parts/scroll_bar.dart' hide WinXpScrollFrame;
export 'src/parts/scroll_behavior.dart';
export 'src/parts/search_field.dart';
export 'src/parts/section_header.dart';
export 'src/parts/select.dart';
export 'src/parts/sidebar.dart';
export 'src/parts/skeleton.dart';
export 'src/parts/slider.dart';
export 'src/parts/split_view.dart';
export 'src/parts/start_menu.dart';
export 'src/parts/status_bar.dart';
export 'src/parts/status_view.dart';
export 'src/parts/step_progress.dart';
export 'src/parts/switch.dart';
export 'src/parts/table.dart';
export 'src/parts/tabs.dart';
export 'src/parts/taskbar.dart';
export 'src/parts/text_field.dart';
export 'src/parts/text_menu.dart' show WinXpTextContextMenu;
export 'src/parts/time_field.dart';
export 'src/parts/title_bar.dart' show WinXpTitleButton;
export 'src/parts/toast.dart';
export 'src/parts/toolbar.dart';
export 'src/parts/tooltip.dart';
export 'src/parts/tree.dart';
export 'src/parts/window.dart';
export 'src/parts/work_mark.dart';
export 'src/theme/colors.dart';
export 'src/theme/fonts.dart';
export 'src/theme/style.dart';
export 'src/theme/text_theme.dart';
export 'src/theme/theme.dart';
