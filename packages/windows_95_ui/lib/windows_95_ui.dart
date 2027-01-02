/// A design system in the style of Windows 95 and 98.
library;

export 'package:flutter/services.dart'
    show TextCapitalization, TextInputAction, TextInputType;
export 'package:flutter/widgets.dart';
export 'package:ui_core/phone.dart' show RawPhoneNumber;
export 'package:ui_core/ui_core.dart'
    show
        DefaultRawWidgetsLocalizations,
        RawButton,
        RawButtonRole,
        RawCalendarUnit,
        RawDataGridCell,
        RawDataGridChange,
        RawDataGridColumn,
        RawDataGridController,
        RawDataGridGroup,
        RawDataGridPin,
        RawDataGridRange,
        RawDataGridRequest,
        RawDataGridResponse,
        RawDataGridSaved,
        RawDateRange,
        RawDragEdge,
        RawFilter,
        RawFilterCondition,
        RawFilterDate,
        RawFilterField,
        RawFilterGroup,
        RawFilterKind,
        RawFilterOperator,
        RawFilterOption,
        RawFilterWords,
        RawForm,
        RawFormField,
        RawListController,
        RawMoney,
        RawNamedDateRange,
        RawOverlayAnchor,
        RawPopoverSide,
        RawScheduleController,
        RawScheduleEventBuilder,
        RawScheduleEventDetails,
        RawScheduleEventForm,
        RawScheduleHours,
        RawScheduleResource,
        RawScheduleSlot,
        RawScheduleText,
        RawScheduleView,
        RawScheduleZone,
        RawSliverList,
        RawSortDirection,
        RawTableLayout,
        RawTapTargetScope,
        RawTapTargets,
        RawTextField,
        RawTimeOfDay,
        RawTimeRange,
        RawWidgetsLocalizations,
        RawWizardState;

export 'src/app.dart';
export 'src/grid/canvas.dart' hide RenderWin95Paint;
export 'src/grid/device_box.dart' hide Win95DeviceUnits;
export 'src/grid/grid.dart';
export 'src/page_route.dart';
export 'src/parts/access_text.dart' hide Win95AccessWords;
export 'src/parts/action_sheet.dart';
export 'src/parts/app_bar.dart';
export 'src/parts/avatar.dart' show Win95Avatar;
export 'src/parts/avatar_group.dart';
export 'src/parts/banner.dart';
export 'src/parts/bar_chart.dart';
export 'src/parts/breadcrumbs.dart';
export 'src/parts/button.dart';
export 'src/parts/button_group.dart';
export 'src/parts/calendar.dart' hide Win95ChoosingMonth;
export 'src/parts/card.dart';
export 'src/parts/chat_bubble.dart';
export 'src/parts/checkbox_group.dart';
export 'src/parts/chip.dart';
export 'src/parts/choices.dart';
export 'src/parts/code_block.dart';
export 'src/parts/color_picker.dart';
export 'src/parts/combobox.dart';
export 'src/parts/command_palette.dart';
export 'src/parts/confirm.dart';
export 'src/parts/contents.dart';
export 'src/parts/data_grid.dart';
export 'src/parts/date_field.dart';
export 'src/parts/date_picker.dart';
export 'src/parts/description_list.dart';
export 'src/parts/dialog.dart';
export 'src/parts/disclosure.dart';
export 'src/parts/divider.dart';
export 'src/parts/drop_zone.dart';
export 'src/parts/editing.dart' hide win95SelectionControls, win95UnscaledMenu;
export 'src/parts/field.dart';
export 'src/parts/filter_editor.dart';
export 'src/parts/group_box.dart';
export 'src/parts/icon.dart';
export 'src/parts/icon_button.dart';
export 'src/parts/image_viewer.dart';
export 'src/parts/kbd.dart';
export 'src/parts/link.dart';
export 'src/parts/list.dart';
export 'src/parts/list_box.dart';
export 'src/parts/media.dart';
export 'src/parts/mentions.dart';
export 'src/parts/menu.dart'
    hide Win95FieldMenu, Win95MenuAnchor, Win95MenuRow, Win95MenuSurface;
export 'src/parts/money_field.dart';
export 'src/parts/navigation_bar.dart';
export 'src/parts/number_field.dart';
export 'src/parts/otp_field.dart';
export 'src/parts/page_dots.dart';
export 'src/parts/pagination.dart';
export 'src/parts/password_field.dart';
export 'src/parts/phone_field.dart';
export 'src/parts/picture.dart' hide Win95PictureTimes;
export 'src/parts/popover.dart';
export 'src/parts/progress.dart';
export 'src/parts/rating.dart';
export 'src/parts/scaffold.dart';
export 'src/parts/schedule.dart';
export 'src/parts/scroll_bar.dart' hide Win95ScrollFrame, win95ScrollBarWidth;
export 'src/parts/scroll_behavior.dart' hide win95ScrollBarRoom;
export 'src/parts/search_field.dart';
export 'src/parts/section_header.dart';
export 'src/parts/segmented_control.dart' hide win95SegmentWidth;
export 'src/parts/select.dart';
export 'src/parts/sheet.dart' hide win95SheetRoute;
export 'src/parts/side_sheet.dart';
export 'src/parts/skeleton.dart';
export 'src/parts/slider.dart' hide win95SliderThumb, win95ThumbSize;
export 'src/parts/split_button.dart';
export 'src/parts/split_view.dart';
export 'src/parts/status_bar.dart';
export 'src/parts/status_view.dart';
export 'src/parts/step_progress.dart';
export 'src/parts/switch.dart';
export 'src/parts/table.dart';
export 'src/parts/tabs.dart';
export 'src/parts/tag.dart';
export 'src/parts/tag_input.dart';
export 'src/parts/text_field.dart' show Win95TextField;
export 'src/parts/time_field.dart';
export 'src/parts/time_range_picker.dart';
export 'src/parts/timeline.dart';
export 'src/parts/title_bar.dart' show Win95TitleButton;
export 'src/parts/toast.dart';
export 'src/parts/tone.dart' show Win95Tone, Win95ToneSign;
export 'src/parts/toolbar.dart';
export 'src/parts/tooltip.dart';
export 'src/parts/tree.dart';
export 'src/parts/value_pickers.dart';
export 'src/parts/window.dart';
export 'src/parts/wizard.dart';
export 'src/parts/work_mark.dart';
export 'src/parts/accordion.dart';
export 'src/parts/animated_rows.dart';
export 'src/parts/arriving_text.dart';
export 'src/parts/badge.dart' show Win95Badge;
export 'src/parts/board.dart';
export 'src/parts/carousel.dart';
export 'src/parts/chart_parts.dart' show Win95Swatch, win95SeriesColor;
export 'src/parts/charts.dart';
export 'src/parts/circular_progress.dart';
export 'src/parts/counter.dart';
export 'src/parts/follow_end.dart';
export 'src/parts/gauge.dart';
export 'src/parts/heatmap.dart';
export 'src/parts/help_button.dart';
export 'src/parts/meter.dart';
export 'src/parts/navigation_drawer.dart';
export 'src/parts/navigation_places.dart' show Win95Destination;
export 'src/parts/navigation_rail.dart';
export 'src/parts/pie_chart.dart';
export 'src/parts/refresh_indicator.dart';
export 'src/parts/reorderable_list.dart';
export 'src/parts/sound_bars.dart';
export 'src/parts/sparkline.dart' show Win95Sparkline;
export 'src/parts/stat.dart';
export 'src/parts/swap.dart';
export 'src/parts/swipe_actions.dart';
export 'src/parts/tour.dart';
export 'src/theme/colors.dart';
export 'src/theme/device.dart';
export 'src/theme/fonts.dart' hide win95IsMark;
export 'src/theme/style.dart';
export 'src/theme/text_theme.dart';
export 'src/theme/theme.dart';
export 'src/theme/year.dart';
