import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/action_bar.dart';
import '../parts/action_sheet.dart';
import '../parts/alert.dart';
import '../parts/animated_rows.dart';
import '../parts/arriving_text.dart';
import '../parts/avatar.dart';
import '../parts/badge.dart';
import '../parts/board.dart';
import '../parts/breadcrumb.dart';
import '../parts/button.dart';
import '../parts/calendar.dart';
import '../parts/card.dart';
import '../parts/carousel.dart';
import '../parts/charts.dart';
import '../parts/chat_bubble.dart';
import '../parts/choices.dart';
import '../parts/code_block.dart';
import '../parts/collapse.dart';
import '../parts/color_picker.dart';
import '../parts/confirm.dart';
import '../parts/counter.dart';
import '../parts/descriptions.dart';
import '../parts/divider.dart';
import '../parts/drawer.dart';
import '../parts/dropdown.dart';
import '../parts/empty.dart';
import '../parts/float_button.dart';
import '../parts/follow_end.dart';
import '../parts/image.dart';
import '../parts/input.dart';
import '../parts/layout.dart';
import '../parts/link.dart';
import '../parts/list.dart';
import '../parts/menu.dart';
import '../parts/message.dart';
import '../parts/meter.dart';
import '../parts/modal.dart';
import '../parts/nav_bar.dart';
import '../parts/pagination.dart';
import '../parts/picker.dart';
import '../parts/popover.dart';
import '../parts/popup.dart';
import '../parts/progress.dart';
import '../parts/rate.dart';
import '../parts/refresh_indicator.dart';
import '../parts/reorderable_list.dart';
import '../parts/result.dart';
import '../parts/scroll_area.dart';
import '../parts/segmented.dart';
import '../parts/select.dart';
import '../parts/sender.dart';
import '../parts/skeleton.dart';
import '../parts/slider.dart';
import '../parts/sound_bars.dart';
import '../parts/sparkline.dart';
import '../parts/spin.dart';
import '../parts/splitter.dart';
import '../parts/statistic.dart';
import '../parts/steps.dart';
import '../parts/swap.dart';
import '../parts/swipe_action.dart';
import '../parts/tab_bar.dart';
import '../parts/table.dart';
import '../parts/tabs.dart';
import '../parts/tag.dart';
import '../parts/timeline.dart';
import '../parts/toolbar.dart';
import '../parts/tooltip.dart';
import '../parts/tree.dart';
import '../parts/upload.dart';
import '../parts/value_pickers.dart';
import '../parts/work_mark.dart';
import 'colors.dart';
import 'metrics.dart';
import 'resolve.dart';
import 'shape.dart';
import 'style.dart';
import 'text_theme.dart';
import 'tokens.dart';

/// The theme: the colours, text styles, sizes and corners, once for a desktop
/// and once for a phone, and a style for each kind of component.
///
/// All of it is made from a few values:
///
/// ```dart
/// AntApp(
///   theme: AntThemeData.light(
///     primary: AntHue.purple.color,
///     borderRadius: 4,
///     density: AntDensity.compact,
///   ),
///   home: const Films(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AntThemeData with Diagnosticable {
  /// A theme with every value given.
  AntThemeData({
    required this.desktop,
    required this.mobile,
    AntDevice? device,
    @Deprecated('Use device. It goes in 2.0.') AntFormFactor? formFactor,
    RawGlyphs? glyphs,
    this.buttonStyle,
    this.inputStyle,
    this.selectStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.segmentedStyle,
    this.tabsStyle,
    this.menuStyle,
    this.dropdownStyle,
    this.modalStyle,
    this.cardStyle,
    this.listStyle,
    this.listItemStyle,
    this.tagStyle,
    this.badgeStyle,
    this.messageStyle,
    this.spinStyle,
    this.tabBarStyle,
    this.navBarStyle,
    this.popupStyle,
    this.actionSheetStyle,
    this.pickerStyle,
    this.swipeActionStyle,
    this.linkStyle,
    this.dividerStyle,
    this.avatarStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.alertStyle,
    this.progressStyle,
    this.skeletonStyle,
    this.emptyStyle,
    this.resultStyle,
    this.breadcrumbStyle,
    this.collapseStyle,
    this.descriptionsStyle,
    this.calendarStyle,
    this.sliderStyle,
    this.rateStyle,
    this.stepsStyle,
    this.timelineStyle,
    this.paginationStyle,
    this.pageIndicatorStyle,
    this.statisticStyle,
    this.tableStyle,
    this.treeStyle,
    this.drawerStyle,
    this.splitterStyle,
    this.floatButtonStyle,
    this.layoutStyle,
    this.siderStyle,
    this.reorderableListStyle,
    this.boardStyle,
    this.carouselStyle,
    this.refreshIndicatorStyle,
    this.animatedRowsStyle,
    this.swapStyle,
    this.counterStyle,
    this.toolbarStyle,
    this.scrollAreaStyle,
    this.imageStyle,
    this.uploadStyle,
    this.colorPickerStyle,
    this.chartStyle,
    this.sparklineStyle,
    this.chatBubbleStyle,
    this.senderStyle,
    this.arrivingTextStyle,
    this.followEndStyle,
    this.workMarkStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.actionBarStyle,
    this.confirmStyle,
    this.valuePickerStyle,
    this.meterStyle,
  }) : device = device ?? _deviceOf(formFactor),
       glyphs = glyphs ?? antGlyphs;

  static AntDevice? _deviceOf(AntFormFactor? formFactor) =>
      switch (formFactor) {
        null => null,
        AntFormFactor.desktop => AntDevice.desktop,
        AntFormFactor.mobile => AntDevice.mobile,
      };

  /// The light theme.
  ///
  /// The other colours are made from [primary], [success], [warning] and
  /// [error]. [fontSize] is the size of text, [borderRadius] the corners of a
  /// button and [controlHeight] its height on a desktop.
  ///
  /// [device] sets whose components are shown, as [AntApp.device] does; when null,
  /// a window narrower than 600 shows the phone's and a wider one the desktop's.
  /// [density] is for a desktop and a tablet.
  factory AntThemeData.light({
    Color primary = AntColors.daybreak,
    Color? success,
    Color? warning,
    Color? error,
    RawTypeface typeface = AntTextTheme.systemTypeface,
    RawTypeface codeTypeface = AntTextTheme.systemTypeface,
    double fontSize = 14,
    double borderRadius = 6,
    double controlHeight = 32,
    AntDensity density = AntDensity.standard,
    AntDevice? device,
    @Deprecated('Use device. It goes in 2.0.') AntFormFactor? formFactor,
    RawGlyphs? glyphs,
    AntStyle? buttonStyle,
    AntStyle? inputStyle,
    AntStyle? selectStyle,
    AntStyle? checkboxStyle,
    AntStyle? radioStyle,
    AntStyle? switchStyle,
    AntStyle? segmentedStyle,
    AntStyle? tabsStyle,
    AntStyle? menuStyle,
    AntStyle? dropdownStyle,
    AntStyle? modalStyle,
    AntStyle? cardStyle,
    AntStyle? listStyle,
    AntStyle? listItemStyle,
    AntStyle? tagStyle,
    AntStyle? badgeStyle,
    AntStyle? messageStyle,
    AntStyle? spinStyle,
    AntStyle? tabBarStyle,
    AntStyle? navBarStyle,
    AntStyle? popupStyle,
    AntStyle? actionSheetStyle,
    AntStyle? pickerStyle,
    AntStyle? swipeActionStyle,
    AntStyle? linkStyle,
    AntStyle? dividerStyle,
    AntStyle? avatarStyle,
    AntStyle? tooltipStyle,
    AntStyle? popoverStyle,
    AntStyle? alertStyle,
    AntStyle? progressStyle,
    AntStyle? skeletonStyle,
    AntStyle? emptyStyle,
    AntStyle? resultStyle,
    AntStyle? breadcrumbStyle,
    AntStyle? collapseStyle,
    AntStyle? descriptionsStyle,
    AntStyle? calendarStyle,
    AntStyle? sliderStyle,
    AntStyle? rateStyle,
    AntStyle? stepsStyle,
    AntStyle? timelineStyle,
    AntStyle? paginationStyle,
    AntStyle? pageIndicatorStyle,
    AntStyle? statisticStyle,
    AntStyle? tableStyle,
    AntStyle? treeStyle,
    AntStyle? drawerStyle,
    AntStyle? splitterStyle,
    AntStyle? floatButtonStyle,
    AntStyle? layoutStyle,
    AntStyle? siderStyle,
    AntStyle? reorderableListStyle,
    AntStyle? boardStyle,
    AntStyle? carouselStyle,
    AntStyle? refreshIndicatorStyle,
    AntStyle? animatedRowsStyle,
    AntStyle? swapStyle,
    AntStyle? counterStyle,
    AntStyle? toolbarStyle,
    AntStyle? scrollAreaStyle,
    AntStyle? imageStyle,
    AntStyle? uploadStyle,
    AntStyle? colorPickerStyle,
    AntStyle? chartStyle,
    AntStyle? sparklineStyle,
    AntStyle? chatBubbleStyle,
    AntStyle? senderStyle,
    AntStyle? arrivingTextStyle,
    AntStyle? followEndStyle,
    AntStyle? workMarkStyle,
    AntStyle? codeBlockStyle,
    AntStyle? soundBarsStyle,
    AntStyle? actionBarStyle,
    AntStyle? confirmStyle,
    AntStyle? valuePickerStyle,
    AntStyle? meterStyle,
  }) => AntThemeData(
    desktop: _desktop(
      dark: false,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
      controlHeight: controlHeight,
      density: density,
    ),
    mobile: _mobile(
      dark: false,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
    ),
    device: device ?? _deviceOf(formFactor),
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    inputStyle: inputStyle,
    selectStyle: selectStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    segmentedStyle: segmentedStyle,
    tabsStyle: tabsStyle,
    menuStyle: menuStyle,
    dropdownStyle: dropdownStyle,
    modalStyle: modalStyle,
    cardStyle: cardStyle,
    listStyle: listStyle,
    listItemStyle: listItemStyle,
    tagStyle: tagStyle,
    badgeStyle: badgeStyle,
    messageStyle: messageStyle,
    spinStyle: spinStyle,
    tabBarStyle: tabBarStyle,
    navBarStyle: navBarStyle,
    popupStyle: popupStyle,
    actionSheetStyle: actionSheetStyle,
    pickerStyle: pickerStyle,
    swipeActionStyle: swipeActionStyle,
    linkStyle: linkStyle,
    dividerStyle: dividerStyle,
    avatarStyle: avatarStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    alertStyle: alertStyle,
    progressStyle: progressStyle,
    skeletonStyle: skeletonStyle,
    emptyStyle: emptyStyle,
    resultStyle: resultStyle,
    breadcrumbStyle: breadcrumbStyle,
    collapseStyle: collapseStyle,
    descriptionsStyle: descriptionsStyle,
    calendarStyle: calendarStyle,
    sliderStyle: sliderStyle,
    rateStyle: rateStyle,
    stepsStyle: stepsStyle,
    timelineStyle: timelineStyle,
    paginationStyle: paginationStyle,
    pageIndicatorStyle: pageIndicatorStyle,
    statisticStyle: statisticStyle,
    tableStyle: tableStyle,
    treeStyle: treeStyle,
    drawerStyle: drawerStyle,
    splitterStyle: splitterStyle,
    floatButtonStyle: floatButtonStyle,
    layoutStyle: layoutStyle,
    siderStyle: siderStyle,
    reorderableListStyle: reorderableListStyle,
    boardStyle: boardStyle,
    carouselStyle: carouselStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    animatedRowsStyle: animatedRowsStyle,
    swapStyle: swapStyle,
    counterStyle: counterStyle,
    toolbarStyle: toolbarStyle,
    scrollAreaStyle: scrollAreaStyle,
    imageStyle: imageStyle,
    uploadStyle: uploadStyle,
    colorPickerStyle: colorPickerStyle,
    chartStyle: chartStyle,
    sparklineStyle: sparklineStyle,
    chatBubbleStyle: chatBubbleStyle,
    senderStyle: senderStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    actionBarStyle: actionBarStyle,
    confirmStyle: confirmStyle,
    valuePickerStyle: valuePickerStyle,
    meterStyle: meterStyle,
  );

  /// The dark theme, with the same parameters as [AntThemeData.light].
  factory AntThemeData.dark({
    Color primary = AntColors.daybreak,
    Color? success,
    Color? warning,
    Color? error,
    RawTypeface typeface = AntTextTheme.systemTypeface,
    RawTypeface codeTypeface = AntTextTheme.systemTypeface,
    double fontSize = 14,
    double borderRadius = 6,
    double controlHeight = 32,
    AntDensity density = AntDensity.standard,
    AntDevice? device,
    @Deprecated('Use device. It goes in 2.0.') AntFormFactor? formFactor,
    RawGlyphs? glyphs,
    AntStyle? buttonStyle,
    AntStyle? inputStyle,
    AntStyle? selectStyle,
    AntStyle? checkboxStyle,
    AntStyle? radioStyle,
    AntStyle? switchStyle,
    AntStyle? segmentedStyle,
    AntStyle? tabsStyle,
    AntStyle? menuStyle,
    AntStyle? dropdownStyle,
    AntStyle? modalStyle,
    AntStyle? cardStyle,
    AntStyle? listStyle,
    AntStyle? listItemStyle,
    AntStyle? tagStyle,
    AntStyle? badgeStyle,
    AntStyle? messageStyle,
    AntStyle? spinStyle,
    AntStyle? tabBarStyle,
    AntStyle? navBarStyle,
    AntStyle? popupStyle,
    AntStyle? actionSheetStyle,
    AntStyle? pickerStyle,
    AntStyle? swipeActionStyle,
    AntStyle? linkStyle,
    AntStyle? dividerStyle,
    AntStyle? avatarStyle,
    AntStyle? tooltipStyle,
    AntStyle? popoverStyle,
    AntStyle? alertStyle,
    AntStyle? progressStyle,
    AntStyle? skeletonStyle,
    AntStyle? emptyStyle,
    AntStyle? resultStyle,
    AntStyle? breadcrumbStyle,
    AntStyle? collapseStyle,
    AntStyle? descriptionsStyle,
    AntStyle? calendarStyle,
    AntStyle? sliderStyle,
    AntStyle? rateStyle,
    AntStyle? stepsStyle,
    AntStyle? timelineStyle,
    AntStyle? paginationStyle,
    AntStyle? pageIndicatorStyle,
    AntStyle? statisticStyle,
    AntStyle? tableStyle,
    AntStyle? treeStyle,
    AntStyle? drawerStyle,
    AntStyle? splitterStyle,
    AntStyle? floatButtonStyle,
    AntStyle? layoutStyle,
    AntStyle? siderStyle,
    AntStyle? reorderableListStyle,
    AntStyle? boardStyle,
    AntStyle? carouselStyle,
    AntStyle? refreshIndicatorStyle,
    AntStyle? animatedRowsStyle,
    AntStyle? swapStyle,
    AntStyle? counterStyle,
    AntStyle? toolbarStyle,
    AntStyle? scrollAreaStyle,
    AntStyle? imageStyle,
    AntStyle? uploadStyle,
    AntStyle? colorPickerStyle,
    AntStyle? chartStyle,
    AntStyle? sparklineStyle,
    AntStyle? chatBubbleStyle,
    AntStyle? senderStyle,
    AntStyle? arrivingTextStyle,
    AntStyle? followEndStyle,
    AntStyle? workMarkStyle,
    AntStyle? codeBlockStyle,
    AntStyle? soundBarsStyle,
    AntStyle? actionBarStyle,
    AntStyle? confirmStyle,
    AntStyle? valuePickerStyle,
    AntStyle? meterStyle,
  }) => AntThemeData(
    desktop: _desktop(
      dark: true,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
      controlHeight: controlHeight,
      density: density,
    ),
    mobile: _mobile(
      dark: true,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
    ),
    device: device ?? _deviceOf(formFactor),
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    inputStyle: inputStyle,
    selectStyle: selectStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    segmentedStyle: segmentedStyle,
    tabsStyle: tabsStyle,
    menuStyle: menuStyle,
    dropdownStyle: dropdownStyle,
    modalStyle: modalStyle,
    cardStyle: cardStyle,
    listStyle: listStyle,
    listItemStyle: listItemStyle,
    tagStyle: tagStyle,
    badgeStyle: badgeStyle,
    messageStyle: messageStyle,
    spinStyle: spinStyle,
    tabBarStyle: tabBarStyle,
    navBarStyle: navBarStyle,
    popupStyle: popupStyle,
    actionSheetStyle: actionSheetStyle,
    pickerStyle: pickerStyle,
    swipeActionStyle: swipeActionStyle,
    linkStyle: linkStyle,
    dividerStyle: dividerStyle,
    avatarStyle: avatarStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    alertStyle: alertStyle,
    progressStyle: progressStyle,
    skeletonStyle: skeletonStyle,
    emptyStyle: emptyStyle,
    resultStyle: resultStyle,
    breadcrumbStyle: breadcrumbStyle,
    collapseStyle: collapseStyle,
    descriptionsStyle: descriptionsStyle,
    calendarStyle: calendarStyle,
    sliderStyle: sliderStyle,
    rateStyle: rateStyle,
    stepsStyle: stepsStyle,
    timelineStyle: timelineStyle,
    paginationStyle: paginationStyle,
    pageIndicatorStyle: pageIndicatorStyle,
    statisticStyle: statisticStyle,
    tableStyle: tableStyle,
    treeStyle: treeStyle,
    drawerStyle: drawerStyle,
    splitterStyle: splitterStyle,
    floatButtonStyle: floatButtonStyle,
    layoutStyle: layoutStyle,
    siderStyle: siderStyle,
    reorderableListStyle: reorderableListStyle,
    boardStyle: boardStyle,
    carouselStyle: carouselStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    animatedRowsStyle: animatedRowsStyle,
    swapStyle: swapStyle,
    counterStyle: counterStyle,
    toolbarStyle: toolbarStyle,
    scrollAreaStyle: scrollAreaStyle,
    imageStyle: imageStyle,
    uploadStyle: uploadStyle,
    colorPickerStyle: colorPickerStyle,
    chartStyle: chartStyle,
    sparklineStyle: sparklineStyle,
    chatBubbleStyle: chatBubbleStyle,
    senderStyle: senderStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    actionBarStyle: actionBarStyle,
    confirmStyle: confirmStyle,
    valuePickerStyle: valuePickerStyle,
    meterStyle: meterStyle,
  );

  static AntTokens _desktop({
    required bool dark,
    required Color primary,
    required Color? success,
    required Color? warning,
    required Color? error,
    required RawTypeface typeface,
    required RawTypeface codeTypeface,
    required double fontSize,
    required double borderRadius,
    required double controlHeight,
    required AntDensity density,
  }) {
    final colors = AntColors.desktop(
      dark: dark,
      primary: primary,
      info: primary,
      success: success ?? const Color(0xFF52C41A),
      warning: warning ?? const Color(0xFFFAAD14),
      error: error ?? const Color(0xFFFF4D4F),
    );
    return AntTokens(
      colors: colors,
      textTheme: AntTextTheme.desktop(
        colors,
        fontSize: fontSize,
        density: density,
        typeface: typeface,
        codeTypeface: codeTypeface,
      ),
      metrics: AntMetrics.desktop(
        controlHeight: controlHeight,
        density: density,
      ),
      corners: AntCorners.desktop(borderRadius),
    );
  }

  static AntTokens _mobile({
    required bool dark,
    required Color primary,
    required Color? success,
    required Color? warning,
    required Color? error,
    required RawTypeface typeface,
    required RawTypeface codeTypeface,
    required double fontSize,
    required double borderRadius,
  }) {
    final colors = AntColors.mobile(
      dark: dark,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
    );
    return AntTokens(
      colors: colors,
      textTheme: AntTextTheme.mobile(
        colors,
        fontSize: fontSize,
        typeface: typeface,
        codeTypeface: codeTypeface,
      ),
      metrics: AntMetrics.mobile,
      corners: AntCorners.mobile(borderRadius),
    );
  }

  /// The colours, text styles, sizes and corners on a desktop. A tablet has the
  /// same, and its controls are a step larger.
  final AntTokens desktop;

  /// The colours, text styles, sizes and corners on a phone.
  final AntTokens mobile;

  /// The device whose components are shown; when null, by the width of the
  /// window: a phone's below 600, else a desktop's.
  ///
  /// The theme that [AntTheme.of] returns always has one.
  final AntDevice? device;

  /// The old name of [device], for a desktop or a phone alone.
  @Deprecated('Use device. It goes in 2.0.')
  AntFormFactor? get formFactor => switch (device) {
    null => null,
    AntDevice.desktop || AntDevice.tablet => AntFormFactor.desktop,
    AntDevice.mobile => AntFormFactor.mobile,
  };

  /// The icons of the components, such as the one to close.
  final RawGlyphs glyphs;

  /// The style of every [AntButton].
  final AntStyle? buttonStyle;

  /// The style of every [AntInput] and [AntSearch].
  final AntStyle? inputStyle;

  /// The style of every [AntSelect].
  final AntStyle? selectStyle;

  /// The style of every [AntCheckbox].
  final AntStyle? checkboxStyle;

  /// The style of every [AntRadio].
  final AntStyle? radioStyle;

  /// The style of every [AntSwitch].
  final AntStyle? switchStyle;

  /// The style of every [AntSegmented].
  final AntStyle? segmentedStyle;

  /// The style of every [AntTabs].
  final AntStyle? tabsStyle;

  /// The style of every [AntMenu].
  final AntStyle? menuStyle;

  /// The style of every list that opens over the page, such as that of an
  /// [AntDropdown] or an [AntSelect].
  final AntStyle? dropdownStyle;

  /// The style of every [AntModal].
  final AntStyle? modalStyle;

  /// The style of every [AntCard].
  final AntStyle? cardStyle;

  /// The style of every [AntList].
  final AntStyle? listStyle;

  /// The style of every [AntListItem].
  final AntStyle? listItemStyle;

  /// The style of every [AntTag].
  final AntStyle? tagStyle;

  /// The style of every [AntBadge].
  final AntStyle? badgeStyle;

  /// The style of every message that [showAntMessage] shows.
  final AntStyle? messageStyle;

  /// The style of every [AntSpin].
  final AntStyle? spinStyle;

  /// The style of every [AntTabBar].
  final AntStyle? tabBarStyle;

  /// The style of every [AntNavBar].
  final AntStyle? navBarStyle;

  /// The style of every [AntPopup].
  final AntStyle? popupStyle;

  /// The style of every [AntActionSheet].
  final AntStyle? actionSheetStyle;

  /// The style of every [AntPicker].
  final AntStyle? pickerStyle;

  /// The style of every action behind an [AntSwipeAction].
  final AntStyle? swipeActionStyle;

  /// The style of every [AntLink].
  final AntStyle? linkStyle;

  /// The style of every [AntDivider].
  final AntStyle? dividerStyle;

  /// The style of every [AntAvatar].
  final AntStyle? avatarStyle;

  /// The style of every [AntTooltip].
  final AntStyle? tooltipStyle;

  /// The style of every [AntPopover].
  final AntStyle? popoverStyle;

  /// The style of every [AntAlert].
  final AntStyle? alertStyle;

  /// The style of every [AntProgress].
  final AntStyle? progressStyle;

  /// The style of every [AntSkeleton].
  final AntStyle? skeletonStyle;

  /// The style of every [AntEmpty].
  final AntStyle? emptyStyle;

  /// The style of every [AntResult].
  final AntStyle? resultStyle;

  /// The style of the links in every [AntBreadcrumb].
  final AntStyle? breadcrumbStyle;

  /// The style of every [AntCollapse].
  final AntStyle? collapseStyle;

  /// The style of every [AntDescriptions].
  final AntStyle? descriptionsStyle;

  /// The style of every [AntCalendar].
  final AntStyle? calendarStyle;

  /// The style of every [AntSlider] and [AntRangeSlider].
  final AntStyle? sliderStyle;

  /// The style of every [AntRate].
  final AntStyle? rateStyle;

  /// The style of every [AntSteps].
  final AntStyle? stepsStyle;

  /// The style of every [AntTimeline].
  final AntStyle? timelineStyle;

  /// The style of every [AntPagination].
  final AntStyle? paginationStyle;

  /// The style of every [AntPageIndicator].
  final AntStyle? pageIndicatorStyle;

  /// The style of every [AntStatistic].
  final AntStyle? statisticStyle;

  /// The style of every [AntTable], [AntDataTable] and [AntDataGrid].
  final AntStyle? tableStyle;

  /// The style of every [AntTree].
  final AntStyle? treeStyle;

  /// The style of every [AntDrawer].
  final AntStyle? drawerStyle;

  /// The style of every [AntSplitter].
  final AntStyle? splitterStyle;

  /// The style of every [AntFloatButton].
  final AntStyle? floatButtonStyle;

  /// The style of every [AntLayout].
  final AntStyle? layoutStyle;

  /// The style of every [AntSider].
  final AntStyle? siderStyle;

  /// The style of every [AntReorderableList].
  final AntStyle? reorderableListStyle;

  /// The style of every [AntBoard].
  final AntStyle? boardStyle;

  /// The style of every [AntCarousel].
  final AntStyle? carouselStyle;

  /// The style of every [AntRefreshIndicator].
  final AntStyle? refreshIndicatorStyle;

  /// The style of every [AntAnimatedRows].
  final AntStyle? animatedRowsStyle;

  /// The style of every [AntSwap].
  final AntStyle? swapStyle;

  /// The style of every [AntCounter].
  final AntStyle? counterStyle;

  /// The style of every [AntToolbar].
  final AntStyle? toolbarStyle;

  /// The style of every [AntScrollArea].
  final AntStyle? scrollAreaStyle;

  /// The style of every [AntImage].
  final AntStyle? imageStyle;

  /// The style of every [AntUploadZone], [AntUploadList] and
  /// [AntUploadPictures].
  final AntStyle? uploadStyle;

  /// The style of every [AntColorPicker].
  final AntStyle? colorPickerStyle;

  /// The style of every [AntLineChart] and of all other charts.
  final AntStyle? chartStyle;

  /// The style of every [AntSparkline].
  final AntStyle? sparklineStyle;

  /// The style of every [AntChatBubble].
  final AntStyle? chatBubbleStyle;

  /// The style of every [AntSender].
  final AntStyle? senderStyle;

  /// The style of every [AntArrivingText].
  final AntStyle? arrivingTextStyle;

  /// The style of every [AntFollowEnd].
  final AntStyle? followEndStyle;

  /// The style of every [AntWorkMark].
  final AntStyle? workMarkStyle;

  /// The style of every [AntCodeBlock].
  final AntStyle? codeBlockStyle;

  /// The style of every [AntSoundBars].
  final AntStyle? soundBarsStyle;

  /// The style of every [AntActionBar].
  final AntStyle? actionBarStyle;

  /// The style of every [AntSlideToConfirm] and [AntHoldToConfirm].
  final AntStyle? confirmStyle;

  /// The style of every [AntDialPicker] and [AntRulerPicker].
  final AntStyle? valuePickerStyle;

  /// The style of every [AntMeter].
  final AntStyle? meterStyle;

  /// Whether the phone's components are shown. Correct in the theme that
  /// [AntTheme.of] returns.
  bool get isMobile => device == AntDevice.mobile;

  /// The colours, text styles, sizes and corners of the components that are
  /// shown.
  late final AntTokens tokens = switch (device) {
    AntDevice.mobile => mobile,
    AntDevice.tablet => desktop.copyWith(metrics: desktop.metrics.forTablet),
    AntDevice.desktop || null => desktop,
  };

  /// The colours.
  AntColors get colors => tokens.colors;

  /// The text styles.
  AntTextTheme get textTheme => tokens.textTheme;

  /// The heights and spaces.
  AntMetrics get metrics => tokens.metrics;

  /// The corners of the theme.
  AntCorners get corners => tokens.corners;

  /// Whether this is a dark theme.
  bool get isDark => colors.isDark;

  /// This theme with the components of [formFactor].
  @Deprecated('Use copyWith(device: …). It goes in 2.0.')
  AntThemeData at(AntFormFactor formFactor) =>
      formFactor == this.formFactor ? this : copyWith(formFactor: formFactor);

  /// A copy with the values given changed.
  AntThemeData copyWith({
    AntTokens? desktop,
    AntTokens? mobile,
    AntDevice? device,
    @Deprecated('Use device. It goes in 2.0.') AntFormFactor? formFactor,
    RawGlyphs? glyphs,
    AntStyle? buttonStyle,
    AntStyle? inputStyle,
    AntStyle? selectStyle,
    AntStyle? checkboxStyle,
    AntStyle? radioStyle,
    AntStyle? switchStyle,
    AntStyle? segmentedStyle,
    AntStyle? tabsStyle,
    AntStyle? menuStyle,
    AntStyle? dropdownStyle,
    AntStyle? modalStyle,
    AntStyle? cardStyle,
    AntStyle? listStyle,
    AntStyle? listItemStyle,
    AntStyle? tagStyle,
    AntStyle? badgeStyle,
    AntStyle? messageStyle,
    AntStyle? spinStyle,
    AntStyle? tabBarStyle,
    AntStyle? navBarStyle,
    AntStyle? popupStyle,
    AntStyle? actionSheetStyle,
    AntStyle? pickerStyle,
    AntStyle? swipeActionStyle,
    AntStyle? linkStyle,
    AntStyle? dividerStyle,
    AntStyle? avatarStyle,
    AntStyle? tooltipStyle,
    AntStyle? popoverStyle,
    AntStyle? alertStyle,
    AntStyle? progressStyle,
    AntStyle? skeletonStyle,
    AntStyle? emptyStyle,
    AntStyle? resultStyle,
    AntStyle? breadcrumbStyle,
    AntStyle? collapseStyle,
    AntStyle? descriptionsStyle,
    AntStyle? calendarStyle,
    AntStyle? sliderStyle,
    AntStyle? rateStyle,
    AntStyle? stepsStyle,
    AntStyle? timelineStyle,
    AntStyle? paginationStyle,
    AntStyle? pageIndicatorStyle,
    AntStyle? statisticStyle,
    AntStyle? tableStyle,
    AntStyle? treeStyle,
    AntStyle? drawerStyle,
    AntStyle? splitterStyle,
    AntStyle? floatButtonStyle,
    AntStyle? layoutStyle,
    AntStyle? siderStyle,
    AntStyle? reorderableListStyle,
    AntStyle? boardStyle,
    AntStyle? carouselStyle,
    AntStyle? refreshIndicatorStyle,
    AntStyle? animatedRowsStyle,
    AntStyle? swapStyle,
    AntStyle? counterStyle,
    AntStyle? toolbarStyle,
    AntStyle? scrollAreaStyle,
    AntStyle? imageStyle,
    AntStyle? uploadStyle,
    AntStyle? colorPickerStyle,
    AntStyle? chartStyle,
    AntStyle? sparklineStyle,
    AntStyle? chatBubbleStyle,
    AntStyle? senderStyle,
    AntStyle? arrivingTextStyle,
    AntStyle? followEndStyle,
    AntStyle? workMarkStyle,
    AntStyle? codeBlockStyle,
    AntStyle? soundBarsStyle,
    AntStyle? actionBarStyle,
    AntStyle? confirmStyle,
    AntStyle? valuePickerStyle,
    AntStyle? meterStyle,
  }) => AntThemeData(
    desktop: desktop ?? this.desktop,
    mobile: mobile ?? this.mobile,
    device: device ?? _deviceOf(formFactor) ?? this.device,
    glyphs: glyphs ?? this.glyphs,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    inputStyle: inputStyle ?? this.inputStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    tabsStyle: tabsStyle ?? this.tabsStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    dropdownStyle: dropdownStyle ?? this.dropdownStyle,
    modalStyle: modalStyle ?? this.modalStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listStyle: listStyle ?? this.listStyle,
    listItemStyle: listItemStyle ?? this.listItemStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    messageStyle: messageStyle ?? this.messageStyle,
    spinStyle: spinStyle ?? this.spinStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    navBarStyle: navBarStyle ?? this.navBarStyle,
    popupStyle: popupStyle ?? this.popupStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    pickerStyle: pickerStyle ?? this.pickerStyle,
    swipeActionStyle: swipeActionStyle ?? this.swipeActionStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    alertStyle: alertStyle ?? this.alertStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    emptyStyle: emptyStyle ?? this.emptyStyle,
    resultStyle: resultStyle ?? this.resultStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    collapseStyle: collapseStyle ?? this.collapseStyle,
    descriptionsStyle: descriptionsStyle ?? this.descriptionsStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    rateStyle: rateStyle ?? this.rateStyle,
    stepsStyle: stepsStyle ?? this.stepsStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    pageIndicatorStyle: pageIndicatorStyle ?? this.pageIndicatorStyle,
    statisticStyle: statisticStyle ?? this.statisticStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    drawerStyle: drawerStyle ?? this.drawerStyle,
    splitterStyle: splitterStyle ?? this.splitterStyle,
    floatButtonStyle: floatButtonStyle ?? this.floatButtonStyle,
    layoutStyle: layoutStyle ?? this.layoutStyle,
    siderStyle: siderStyle ?? this.siderStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    imageStyle: imageStyle ?? this.imageStyle,
    uploadStyle: uploadStyle ?? this.uploadStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    sparklineStyle: sparklineStyle ?? this.sparklineStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    senderStyle: senderStyle ?? this.senderStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    actionBarStyle: actionBarStyle ?? this.actionBarStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    valuePickerStyle: valuePickerStyle ?? this.valuePickerStyle,
    meterStyle: meterStyle ?? this.meterStyle,
  );

  /// Between [a] and [b], to animate a change of theme.
  static AntThemeData lerp(AntThemeData a, AntThemeData b, double t) =>
      identical(a, b)
      ? a
      : (t < 0.5 ? a : b).copyWith(
          desktop: AntTokens.lerp(a.desktop, b.desktop, t),
          mobile: AntTokens.lerp(a.mobile, b.mobile, t),
        );

  List<Object?> get _all => [
    desktop,
    mobile,
    device,
    glyphs,
    buttonStyle,
    inputStyle,
    selectStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    segmentedStyle,
    tabsStyle,
    menuStyle,
    dropdownStyle,
    modalStyle,
    cardStyle,
    listStyle,
    listItemStyle,
    tagStyle,
    badgeStyle,
    messageStyle,
    spinStyle,
    tabBarStyle,
    navBarStyle,
    popupStyle,
    actionSheetStyle,
    pickerStyle,
    swipeActionStyle,
    linkStyle,
    dividerStyle,
    avatarStyle,
    tooltipStyle,
    popoverStyle,
    alertStyle,
    progressStyle,
    skeletonStyle,
    emptyStyle,
    resultStyle,
    breadcrumbStyle,
    collapseStyle,
    descriptionsStyle,
    calendarStyle,
    sliderStyle,
    rateStyle,
    stepsStyle,
    timelineStyle,
    paginationStyle,
    pageIndicatorStyle,
    statisticStyle,
    tableStyle,
    treeStyle,
    drawerStyle,
    splitterStyle,
    floatButtonStyle,
    layoutStyle,
    siderStyle,
    reorderableListStyle,
    boardStyle,
    carouselStyle,
    refreshIndicatorStyle,
    animatedRowsStyle,
    swapStyle,
    counterStyle,
    toolbarStyle,
    scrollAreaStyle,
    imageStyle,
    uploadStyle,
    colorPickerStyle,
    chartStyle,
    sparklineStyle,
    chatBubbleStyle,
    senderStyle,
    arrivingTextStyle,
    followEndStyle,
    workMarkStyle,
    codeBlockStyle,
    soundBarsStyle,
    actionBarStyle,
    confirmStyle,
    valuePickerStyle,
    meterStyle,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AntTokens>('desktop', desktop))
      ..add(DiagnosticsProperty<AntTokens>('mobile', mobile))
      ..add(EnumProperty<AntDevice>('device', device, defaultValue: null));
  }
}

/// Gives the components below it a theme. An [AntApp] has one already.
///
/// {@category Theme}
class AntTheme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const AntTheme({super.key, required this.data, required this.child});

  /// The theme.
  final AntThemeData data;

  /// The widget that gets the theme.
  final Widget child;

  /// The smallest area that reacts to a press: 40 by 40 for a finger and 24 by
  /// 24 for a mouse. A smaller component also reacts around it.
  ///
  /// For other sizes, put a `RawTapTargetScope` around the app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: AntApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final AntThemeData _fallback = AntThemeData.light(
    device: AntDevice.desktop,
  );

  /// The theme above [context]; without one, the light theme for a desktop.
  static AntThemeData of(BuildContext context) => maybeOf(context) ?? _fallback;

  /// The theme above [context]; null when there is none.
  static AntThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AntScope>()?.data;

  /// The icon that the theme above [context] has for [glyph].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  static AntDevice _byWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600
      ? AntDevice.mobile
      : AntDevice.desktop;

  @override
  Widget build(BuildContext context) {
    final data = antResolve(
      this.data,
      device: this.data.device ?? _byWidth(context),
      platform: RawPlatformScope.of(context),
      strong: MediaQuery.maybeHighContrastOf(context) ?? false,
    );
    final themed = _AntScope(
      given: this.data,
      data: data,
      child: AntDefaults(data: data, child: child),
    );
    final targets = RawTapTargets.maybeOf(context) ?? tapTargets;
    return RawTapTargetScope(
      targets: switch (this.data.device) {
        // What is made for a finger is as large to press with a mouse.
        AntDevice.tablet ||
        AntDevice.mobile => targets.copyWith(pointer: targets.touch),
        AntDevice.desktop || null => targets,
      },
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<AntThemeData>('data', data));
  }
}

/// Sets the style of text and icons that have none of their own.
class AntDefaults extends StatelessWidget {
  /// Sets the text and icon styles of [data] for [child].
  const AntDefaults({super.key, required this.data, required this.child});

  /// The theme.
  final AntThemeData data;

  /// The widget that gets them.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final type = data.textTheme;
    return IconTheme(
      data: IconThemeData(
        color: colors.text,
        // As large as the words, as an icon among them is.
        size: type.base.fontSize,
        applyTextScaling: true,
      ),
      child: DefaultSelectionStyle(
        cursorColor: data.isMobile ? colors.primary.base : colors.text,
        selectionColor: colors.primary.base.withValues(alpha: 0.25),
        child: DefaultTextStyle(
          // A phone's running text is small.
          style: data.isMobile ? type.small : type.base,
          child: RawTypefaceScope.merge(
            typefaces: [type.typeface, type.codeTypeface],
            child: child,
          ),
        ),
      ),
    );
  }
}

class _AntScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _AntScope({
    required this.given,
    required this.data,
    required super.child,
  });

  // As the app gave it.
  final AntThemeData given;

  // As this window shows it.
  final AntThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AntTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_AntScope old) =>
      !identical(data, old.data) && data != old.data;
}
