import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/button.dart';
import '../parts/card.dart';
import '../parts/chip.dart';
import '../parts/choices.dart';
import '../parts/dialog.dart';
import '../parts/kit.dart';
import '../parts/list_tile.dart';
import '../parts/navigation.dart';
import '../parts/progress.dart';
import '../parts/segmented.dart';
import '../parts/select.dart';
import '../parts/slider.dart';
import '../parts/tabs.dart';
import '../parts/text_field.dart';
import 'colors.dart';
import 'device.dart';
import 'on_fill.dart';
import 'shape.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// The theme: colours, text styles, corners, and a style for each kind of
/// component.
///
/// ```dart
/// WeApp(
///   theme: WeThemeData.light(
///     accent: const Color(0xFF0A7CFF),
///     // Buttons with small corners, and nothing else.
///     buttonStyle: const WeStyle(
///       borderRadius: WidgetStatePropertyAll(
///         BorderRadius.all(Radius.circular(6)),
///       ),
///     ),
///   ),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class WeThemeData with Diagnosticable {
  /// A theme with every value given.
  WeThemeData({
    required this.colors,
    required this.textTheme,
    this.corners = const WeCorners(),
    this.device,
    RawGlyphs? glyphs,
    this.buttonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.sliderStyle,
    this.selectStyle,
    this.menuStyle,
    this.tabStyle,
    this.segmentedStyle,
    this.chipStyle,
    this.cardStyle,
    this.listTileStyle,
    this.dialogStyle,
    this.toastStyle,
    this.progressStyle,
    this.navigationStyle,
    this.avatarStyle,
    this.floatingActionButtonStyle,
    this.linkStyle,
    this.toggleGroupStyle,
    this.toolbarStyle,
    this.appBarStyle,
    this.paginationStyle,
    this.pageDotsStyle,
    this.stepProgressStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.sheetStyle,
    this.bannerStyle,
    this.commandPaletteStyle,
    this.calendarStyle,
    this.pickerStyle,
    this.ratingStyle,
    this.fileUploadStyle,
    this.disclosureStyle,
    this.listGroupStyle,
    this.sectionHeaderStyle,
    this.badgeStyle,
    this.tagStyle,
    this.mediaStyle,
    this.descriptionListStyle,
    this.timelineStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.treeStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.refreshIndicatorStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.carouselStyle,
    this.chatBubbleStyle,
    this.statusViewStyle,
    this.skeletonStyle,
    this.meterStyle,
    this.chartStyle,
    this.statStyle,
    this.swapStyle,
    this.animatedRowsStyle,
    this.counterStyle,
    this.arrivingTextStyle,
    this.followEndStyle,
    this.workMarkStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.confirmStyle,
    this.mentionsStyle,
    this.imageViewerStyle,
    this.boardStyle,
  }) : glyphs = glyphs ?? weGlyphs;

  static WeColors _colors(WeColors colors, Color? accent) =>
      accent == null ? colors : colors.withAccent(accent);

  /// The dark theme, with the same parameters as [WeThemeData.light].
  factory WeThemeData.dark({
    Color? accent,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    bool care = false,
    WeCorners corners = const WeCorners(),
    WeDevice? device,
    RawGlyphs? glyphs,
    WeStyle? buttonStyle,
    WeStyle? iconButtonStyle,
    WeStyle? textFieldStyle,
    WeStyle? checkboxStyle,
    WeStyle? radioStyle,
    WeStyle? switchStyle,
    WeStyle? sliderStyle,
    WeStyle? selectStyle,
    WeStyle? menuStyle,
    WeStyle? tabStyle,
    WeStyle? segmentedStyle,
    WeStyle? chipStyle,
    WeStyle? cardStyle,
    WeStyle? listTileStyle,
    WeStyle? dialogStyle,
    WeStyle? toastStyle,
    WeStyle? progressStyle,
    WeStyle? navigationStyle,
    WeStyle? avatarStyle,
    WeStyle? floatingActionButtonStyle,
    WeStyle? linkStyle,
    WeStyle? toggleGroupStyle,
    WeStyle? toolbarStyle,
    WeStyle? appBarStyle,
    WeStyle? paginationStyle,
    WeStyle? pageDotsStyle,
    WeStyle? stepProgressStyle,
    WeStyle? tooltipStyle,
    WeStyle? popoverStyle,
    WeStyle? sheetStyle,
    WeStyle? bannerStyle,
    WeStyle? commandPaletteStyle,
    WeStyle? calendarStyle,
    WeStyle? pickerStyle,
    WeStyle? ratingStyle,
    WeStyle? fileUploadStyle,
    WeStyle? disclosureStyle,
    WeStyle? listGroupStyle,
    WeStyle? sectionHeaderStyle,
    WeStyle? badgeStyle,
    WeStyle? tagStyle,
    WeStyle? mediaStyle,
    WeStyle? descriptionListStyle,
    WeStyle? timelineStyle,
    WeStyle? tableStyle,
    WeStyle? dataTableStyle,
    WeStyle? treeStyle,
    WeStyle? reorderableListStyle,
    WeStyle? swipeActionsStyle,
    WeStyle? refreshIndicatorStyle,
    WeStyle? scrollAreaStyle,
    WeStyle? splitViewStyle,
    WeStyle? carouselStyle,
    WeStyle? chatBubbleStyle,
    WeStyle? statusViewStyle,
    WeStyle? skeletonStyle,
    WeStyle? meterStyle,
    WeStyle? chartStyle,
    WeStyle? statStyle,
    WeStyle? swapStyle,
    WeStyle? animatedRowsStyle,
    WeStyle? counterStyle,
    WeStyle? arrivingTextStyle,
    WeStyle? followEndStyle,
    WeStyle? workMarkStyle,
    WeStyle? codeBlockStyle,
    WeStyle? soundBarsStyle,
    WeStyle? confirmStyle,
    WeStyle? mentionsStyle,
    WeStyle? imageViewerStyle,
    WeStyle? boardStyle,
  }) => WeThemeData(
    colors: _colors(care ? WeColors.careDark : WeColors.dark, accent),
    textTheme: WeTextTheme.from(
      care ? WeColors.careDark : WeColors.dark,
      typeface: typeface ?? WeTextTheme.systemTypeface,
      codeTypeface: codeTypeface ?? WeTextTheme.systemTypeface,
    ),
    corners: corners,
    device: device,
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    iconButtonStyle: iconButtonStyle,
    textFieldStyle: textFieldStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    sliderStyle: sliderStyle,
    selectStyle: selectStyle,
    menuStyle: menuStyle,
    tabStyle: tabStyle,
    segmentedStyle: segmentedStyle,
    chipStyle: chipStyle,
    cardStyle: cardStyle,
    listTileStyle: listTileStyle,
    dialogStyle: dialogStyle,
    toastStyle: toastStyle,
    progressStyle: progressStyle,
    navigationStyle: navigationStyle,
    avatarStyle: avatarStyle,
    floatingActionButtonStyle: floatingActionButtonStyle,
    linkStyle: linkStyle,
    toggleGroupStyle: toggleGroupStyle,
    toolbarStyle: toolbarStyle,
    appBarStyle: appBarStyle,
    paginationStyle: paginationStyle,
    pageDotsStyle: pageDotsStyle,
    stepProgressStyle: stepProgressStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    sheetStyle: sheetStyle,
    bannerStyle: bannerStyle,
    commandPaletteStyle: commandPaletteStyle,
    calendarStyle: calendarStyle,
    pickerStyle: pickerStyle,
    ratingStyle: ratingStyle,
    fileUploadStyle: fileUploadStyle,
    disclosureStyle: disclosureStyle,
    listGroupStyle: listGroupStyle,
    sectionHeaderStyle: sectionHeaderStyle,
    badgeStyle: badgeStyle,
    tagStyle: tagStyle,
    mediaStyle: mediaStyle,
    descriptionListStyle: descriptionListStyle,
    timelineStyle: timelineStyle,
    tableStyle: tableStyle,
    dataTableStyle: dataTableStyle,
    treeStyle: treeStyle,
    reorderableListStyle: reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    scrollAreaStyle: scrollAreaStyle,
    splitViewStyle: splitViewStyle,
    carouselStyle: carouselStyle,
    chatBubbleStyle: chatBubbleStyle,
    statusViewStyle: statusViewStyle,
    skeletonStyle: skeletonStyle,
    meterStyle: meterStyle,
    chartStyle: chartStyle,
    statStyle: statStyle,
    swapStyle: swapStyle,
    animatedRowsStyle: animatedRowsStyle,
    counterStyle: counterStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    confirmStyle: confirmStyle,
    mentionsStyle: mentionsStyle,
    imageViewerStyle: imageViewerStyle,
    boardStyle: boardStyle,
  );

  /// The light theme.
  ///
  /// [accent] replaces the green, and [typeface] and [codeTypeface] the fonts
  /// of the device.
  ///
  /// With [care] text has stronger colours. A user who asked the device for
  /// more contrast gets them without it.
  factory WeThemeData.light({
    Color? accent,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    bool care = false,
    WeCorners corners = const WeCorners(),
    WeDevice? device,
    RawGlyphs? glyphs,
    WeStyle? buttonStyle,
    WeStyle? iconButtonStyle,
    WeStyle? textFieldStyle,
    WeStyle? checkboxStyle,
    WeStyle? radioStyle,
    WeStyle? switchStyle,
    WeStyle? sliderStyle,
    WeStyle? selectStyle,
    WeStyle? menuStyle,
    WeStyle? tabStyle,
    WeStyle? segmentedStyle,
    WeStyle? chipStyle,
    WeStyle? cardStyle,
    WeStyle? listTileStyle,
    WeStyle? dialogStyle,
    WeStyle? toastStyle,
    WeStyle? progressStyle,
    WeStyle? navigationStyle,
    WeStyle? avatarStyle,
    WeStyle? floatingActionButtonStyle,
    WeStyle? linkStyle,
    WeStyle? toggleGroupStyle,
    WeStyle? toolbarStyle,
    WeStyle? appBarStyle,
    WeStyle? paginationStyle,
    WeStyle? pageDotsStyle,
    WeStyle? stepProgressStyle,
    WeStyle? tooltipStyle,
    WeStyle? popoverStyle,
    WeStyle? sheetStyle,
    WeStyle? bannerStyle,
    WeStyle? commandPaletteStyle,
    WeStyle? calendarStyle,
    WeStyle? pickerStyle,
    WeStyle? ratingStyle,
    WeStyle? fileUploadStyle,
    WeStyle? disclosureStyle,
    WeStyle? listGroupStyle,
    WeStyle? sectionHeaderStyle,
    WeStyle? badgeStyle,
    WeStyle? tagStyle,
    WeStyle? mediaStyle,
    WeStyle? descriptionListStyle,
    WeStyle? timelineStyle,
    WeStyle? tableStyle,
    WeStyle? dataTableStyle,
    WeStyle? treeStyle,
    WeStyle? reorderableListStyle,
    WeStyle? swipeActionsStyle,
    WeStyle? refreshIndicatorStyle,
    WeStyle? scrollAreaStyle,
    WeStyle? splitViewStyle,
    WeStyle? carouselStyle,
    WeStyle? chatBubbleStyle,
    WeStyle? statusViewStyle,
    WeStyle? skeletonStyle,
    WeStyle? meterStyle,
    WeStyle? chartStyle,
    WeStyle? statStyle,
    WeStyle? swapStyle,
    WeStyle? animatedRowsStyle,
    WeStyle? counterStyle,
    WeStyle? arrivingTextStyle,
    WeStyle? followEndStyle,
    WeStyle? workMarkStyle,
    WeStyle? codeBlockStyle,
    WeStyle? soundBarsStyle,
    WeStyle? confirmStyle,
    WeStyle? mentionsStyle,
    WeStyle? imageViewerStyle,
    WeStyle? boardStyle,
  }) => WeThemeData(
    colors: _colors(care ? WeColors.careLight : WeColors.light, accent),
    textTheme: WeTextTheme.from(
      care ? WeColors.careLight : WeColors.light,
      typeface: typeface ?? WeTextTheme.systemTypeface,
      codeTypeface: codeTypeface ?? WeTextTheme.systemTypeface,
    ),
    corners: corners,
    device: device,
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    iconButtonStyle: iconButtonStyle,
    textFieldStyle: textFieldStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    sliderStyle: sliderStyle,
    selectStyle: selectStyle,
    menuStyle: menuStyle,
    tabStyle: tabStyle,
    segmentedStyle: segmentedStyle,
    chipStyle: chipStyle,
    cardStyle: cardStyle,
    listTileStyle: listTileStyle,
    dialogStyle: dialogStyle,
    toastStyle: toastStyle,
    progressStyle: progressStyle,
    navigationStyle: navigationStyle,
    avatarStyle: avatarStyle,
    floatingActionButtonStyle: floatingActionButtonStyle,
    linkStyle: linkStyle,
    toggleGroupStyle: toggleGroupStyle,
    toolbarStyle: toolbarStyle,
    appBarStyle: appBarStyle,
    paginationStyle: paginationStyle,
    pageDotsStyle: pageDotsStyle,
    stepProgressStyle: stepProgressStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    sheetStyle: sheetStyle,
    bannerStyle: bannerStyle,
    commandPaletteStyle: commandPaletteStyle,
    calendarStyle: calendarStyle,
    pickerStyle: pickerStyle,
    ratingStyle: ratingStyle,
    fileUploadStyle: fileUploadStyle,
    disclosureStyle: disclosureStyle,
    listGroupStyle: listGroupStyle,
    sectionHeaderStyle: sectionHeaderStyle,
    badgeStyle: badgeStyle,
    tagStyle: tagStyle,
    mediaStyle: mediaStyle,
    descriptionListStyle: descriptionListStyle,
    timelineStyle: timelineStyle,
    tableStyle: tableStyle,
    dataTableStyle: dataTableStyle,
    treeStyle: treeStyle,
    reorderableListStyle: reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    scrollAreaStyle: scrollAreaStyle,
    splitViewStyle: splitViewStyle,
    carouselStyle: carouselStyle,
    chatBubbleStyle: chatBubbleStyle,
    statusViewStyle: statusViewStyle,
    skeletonStyle: skeletonStyle,
    meterStyle: meterStyle,
    chartStyle: chartStyle,
    statStyle: statStyle,
    swapStyle: swapStyle,
    animatedRowsStyle: animatedRowsStyle,
    counterStyle: counterStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    confirmStyle: confirmStyle,
    mentionsStyle: mentionsStyle,
    imageViewerStyle: imageViewerStyle,
    boardStyle: boardStyle,
  );

  /// The colours.
  final WeColors colors;

  /// The text styles.
  final WeTextTheme textTheme;

  /// The corners of the components.
  final WeCorners corners;

  /// The device that the components are made for: [WeDevice.desktop] or
  /// [WeDevice.mobile]. When null, they have the sizes of a phone on a computer
  /// too.
  final WeDevice? device;

  /// The icons of the components, such as the one to close.
  final RawGlyphs glyphs;

  /// The style of every [WeButton].
  final WeStyle? buttonStyle;

  /// The style of every [WeIconButton].
  final WeStyle? iconButtonStyle;

  /// The style of every [WeTextField].
  final WeStyle? textFieldStyle;

  /// The style of every [WeCheckbox].
  final WeStyle? checkboxStyle;

  /// The style of every [WeRadio].
  final WeStyle? radioStyle;

  /// The style of every [WeSwitch].
  final WeStyle? switchStyle;

  /// The style of every [WeSlider].
  final WeStyle? sliderStyle;

  /// The style of the field of every [WeSelect].
  final WeStyle? selectStyle;

  /// The style of every menu, such as those of a [WeMenu] and a [WeSelect].
  final WeStyle? menuStyle;

  /// The style of every [WeTabBar].
  final WeStyle? tabStyle;

  /// The style of every [WeSegmentedButton].
  final WeStyle? segmentedStyle;

  /// The style of every [WeChip].
  final WeStyle? chipStyle;

  /// The style of every [WeCard].
  final WeStyle? cardStyle;

  /// The style of every [WeListTile].
  final WeStyle? listTileStyle;

  /// The style of every [WeDialog].
  final WeStyle? dialogStyle;

  /// The style of every toast.
  final WeStyle? toastStyle;

  /// The style of every [WeProgressBar] and [WeSpinner].
  final WeStyle? progressStyle;

  /// The style of the navigation of every [WeScaffold].
  final WeStyle? navigationStyle;

  /// The style of every [WeAvatar].
  final WeStyle? avatarStyle;

  /// The style of every [WeSwap], which uses only its `motion`.
  final WeStyle? swapStyle;

  /// The style of every [WeAnimatedRows], which uses only its `motion`.
  final WeStyle? animatedRowsStyle;

  /// The style of every [WeCounter], which uses only its `motion`.
  final WeStyle? counterStyle;

  /// The style of every [WeArrivingText].
  final WeStyle? arrivingTextStyle;

  /// The style of the button of every [WeFollowEnd].
  final WeStyle? followEndStyle;

  /// The style of every [WeTaskMark].
  final WeStyle? workMarkStyle;

  /// The style of every [WeCodeBlock].
  final WeStyle? codeBlockStyle;

  /// The style of every [WeSoundBars].
  final WeStyle? soundBarsStyle;

  /// The style of every [WeSlideToConfirm] and [WeHoldToConfirm].
  final WeStyle? confirmStyle;

  /// The style of the list of every [WeMentions], over [menuStyle].
  final WeStyle? mentionsStyle;

  /// The style of the buttons of every image viewer, [showWeImageViewer].
  final WeStyle? imageViewerStyle;

  /// The style of the cards of every [WeBoard].
  final WeStyle? boardStyle;

  /// The style of every [WeDisclosure] and [WeAccordion].
  final WeStyle? disclosureStyle;

  /// The style of every [WeListGroup].
  final WeStyle? listGroupStyle;

  /// The style of every [WeSectionHeader].
  final WeStyle? sectionHeaderStyle;

  /// The style of every [WeBadge].
  final WeStyle? badgeStyle;

  /// The style of every [WeTag].
  final WeStyle? tagStyle;

  /// The style of every [WeMedia].
  final WeStyle? mediaStyle;

  /// The style of every [WeDescriptionList].
  final WeStyle? descriptionListStyle;

  /// The style of every [WeTimeline].
  final WeStyle? timelineStyle;

  /// The style of every [WeTable].
  final WeStyle? tableStyle;

  /// The style of every [WeDataTable].
  final WeStyle? dataTableStyle;

  /// The style of the rows of every [WeTree].
  final WeStyle? treeStyle;

  /// The style of every [WeReorderableList].
  final WeStyle? reorderableListStyle;

  /// The style of every [WeSwipeActions].
  final WeStyle? swipeActionsStyle;

  /// The style of every [WeRefreshIndicator].
  final WeStyle? refreshIndicatorStyle;

  /// The style of the scroll bar of every [WeScrollArea].
  final WeStyle? scrollAreaStyle;

  /// The style of the line of every [WeSplitView].
  final WeStyle? splitViewStyle;

  /// The style of every [WeCarousel].
  final WeStyle? carouselStyle;

  /// The style of every [WeBubble].
  final WeStyle? chatBubbleStyle;

  /// The style of every [WeStatusView].
  final WeStyle? statusViewStyle;

  /// The style of every [WeSkeleton].
  final WeStyle? skeletonStyle;

  /// The style of every [WeMeter].
  final WeStyle? meterStyle;

  /// The style of every chart, [WeGauge], [WeHeatmap] and [WeSparkline].
  final WeStyle? chartStyle;

  /// The style of every [WeStat].
  final WeStyle? statStyle;

  /// The style of every [WeFloatingActionButton].
  final WeStyle? floatingActionButtonStyle;

  /// The style of every [WeLink] and [WeBreadcrumb].
  final WeStyle? linkStyle;

  /// The style of every [WeToggleGroup].
  final WeStyle? toggleGroupStyle;

  /// The style of every [WeToolbar].
  final WeStyle? toolbarStyle;

  /// The style of every [WeAppBar].
  final WeStyle? appBarStyle;

  /// The style of every [WePagination].
  final WeStyle? paginationStyle;

  /// The style of every [WePageDots].
  final WeStyle? pageDotsStyle;

  /// The style of every [WeStepProgress].
  final WeStyle? stepProgressStyle;

  /// The style of every [WeTooltip].
  final WeStyle? tooltipStyle;

  /// The style of every [WePopover] and [WeHoverCard], and of the card of a
  /// [WeTour].
  final WeStyle? popoverStyle;

  /// The style of every [WeSheet], [WeSideSheet] and [WeActionSheet].
  final WeStyle? sheetStyle;

  /// The style of every [WeBanner].
  final WeStyle? bannerStyle;

  /// The style of every [WeCommandPalette].
  final WeStyle? commandPaletteStyle;

  /// The style of every [WeCalendar], also of the one that a date field opens.
  final WeStyle? calendarStyle;

  /// The style of every [WeRulerPicker], [WeDialPicker] and [WeWheelPicker].
  final WeStyle? pickerStyle;

  /// The style of every [WeRating].
  final WeStyle? ratingStyle;

  /// The style of every [WeFileUpload].
  final WeStyle? fileUploadStyle;

  /// Whether this is a dark theme.
  bool get isDark => colors.isDark;

  /// A copy with the values you give. New [colors] also change the colours of
  /// the text styles, unless you give a [textTheme] too.
  WeThemeData copyWith({
    WeColors? colors,
    WeTextTheme? textTheme,
    WeCorners? corners,
    WeDevice? device,
    RawGlyphs? glyphs,
    WeStyle? buttonStyle,
    WeStyle? iconButtonStyle,
    WeStyle? textFieldStyle,
    WeStyle? checkboxStyle,
    WeStyle? radioStyle,
    WeStyle? switchStyle,
    WeStyle? sliderStyle,
    WeStyle? selectStyle,
    WeStyle? menuStyle,
    WeStyle? tabStyle,
    WeStyle? segmentedStyle,
    WeStyle? chipStyle,
    WeStyle? cardStyle,
    WeStyle? listTileStyle,
    WeStyle? dialogStyle,
    WeStyle? toastStyle,
    WeStyle? progressStyle,
    WeStyle? navigationStyle,
    WeStyle? avatarStyle,
    WeStyle? floatingActionButtonStyle,
    WeStyle? linkStyle,
    WeStyle? toggleGroupStyle,
    WeStyle? toolbarStyle,
    WeStyle? appBarStyle,
    WeStyle? paginationStyle,
    WeStyle? pageDotsStyle,
    WeStyle? stepProgressStyle,
    WeStyle? tooltipStyle,
    WeStyle? popoverStyle,
    WeStyle? sheetStyle,
    WeStyle? bannerStyle,
    WeStyle? commandPaletteStyle,
    WeStyle? calendarStyle,
    WeStyle? pickerStyle,
    WeStyle? ratingStyle,
    WeStyle? fileUploadStyle,
    WeStyle? disclosureStyle,
    WeStyle? listGroupStyle,
    WeStyle? sectionHeaderStyle,
    WeStyle? badgeStyle,
    WeStyle? tagStyle,
    WeStyle? mediaStyle,
    WeStyle? descriptionListStyle,
    WeStyle? timelineStyle,
    WeStyle? tableStyle,
    WeStyle? dataTableStyle,
    WeStyle? treeStyle,
    WeStyle? reorderableListStyle,
    WeStyle? swipeActionsStyle,
    WeStyle? refreshIndicatorStyle,
    WeStyle? scrollAreaStyle,
    WeStyle? splitViewStyle,
    WeStyle? carouselStyle,
    WeStyle? chatBubbleStyle,
    WeStyle? statusViewStyle,
    WeStyle? skeletonStyle,
    WeStyle? meterStyle,
    WeStyle? chartStyle,
    WeStyle? statStyle,
    WeStyle? swapStyle,
    WeStyle? animatedRowsStyle,
    WeStyle? counterStyle,
    WeStyle? arrivingTextStyle,
    WeStyle? followEndStyle,
    WeStyle? workMarkStyle,
    WeStyle? codeBlockStyle,
    WeStyle? soundBarsStyle,
    WeStyle? confirmStyle,
    WeStyle? mentionsStyle,
    WeStyle? imageViewerStyle,
    WeStyle? boardStyle,
  }) => WeThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : weRecolored(this.textTheme, this.colors, colors)),
    corners: corners ?? this.corners,
    device: device ?? this.device,
    glyphs: glyphs ?? this.glyphs,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    listGroupStyle: listGroupStyle ?? this.listGroupStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    statStyle: statStyle ?? this.statStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    floatingActionButtonStyle:
        floatingActionButtonStyle ?? this.floatingActionButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    pickerStyle: pickerStyle ?? this.pickerStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
  );

  /// Between [a] and [b], to animate a change of theme.
  static WeThemeData lerp(WeThemeData a, WeThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    WeStyle? s(WeStyle? x, WeStyle? y) => RawStyle.lerp(x, y, t);
    return WeThemeData(
      colors: WeColors.lerp(a.colors, b.colors, t),
      textTheme: WeTextTheme.lerp(a.textTheme, b.textTheme, t),
      corners: WeCorners.lerp(a.corners, b.corners, t),
      device: near.device,
      glyphs: near.glyphs,
      buttonStyle: s(a.buttonStyle, b.buttonStyle),
      iconButtonStyle: s(a.iconButtonStyle, b.iconButtonStyle),
      textFieldStyle: s(a.textFieldStyle, b.textFieldStyle),
      checkboxStyle: s(a.checkboxStyle, b.checkboxStyle),
      radioStyle: s(a.radioStyle, b.radioStyle),
      switchStyle: s(a.switchStyle, b.switchStyle),
      sliderStyle: s(a.sliderStyle, b.sliderStyle),
      selectStyle: s(a.selectStyle, b.selectStyle),
      menuStyle: s(a.menuStyle, b.menuStyle),
      tabStyle: s(a.tabStyle, b.tabStyle),
      segmentedStyle: s(a.segmentedStyle, b.segmentedStyle),
      chipStyle: s(a.chipStyle, b.chipStyle),
      cardStyle: s(a.cardStyle, b.cardStyle),
      listTileStyle: s(a.listTileStyle, b.listTileStyle),
      dialogStyle: s(a.dialogStyle, b.dialogStyle),
      toastStyle: s(a.toastStyle, b.toastStyle),
      progressStyle: s(a.progressStyle, b.progressStyle),
      navigationStyle: s(a.navigationStyle, b.navigationStyle),
      avatarStyle: s(a.avatarStyle, b.avatarStyle),
      floatingActionButtonStyle: s(
        a.floatingActionButtonStyle,
        b.floatingActionButtonStyle,
      ),
      linkStyle: s(a.linkStyle, b.linkStyle),
      toggleGroupStyle: s(a.toggleGroupStyle, b.toggleGroupStyle),
      toolbarStyle: s(a.toolbarStyle, b.toolbarStyle),
      appBarStyle: s(a.appBarStyle, b.appBarStyle),
      paginationStyle: s(a.paginationStyle, b.paginationStyle),
      pageDotsStyle: s(a.pageDotsStyle, b.pageDotsStyle),
      stepProgressStyle: s(a.stepProgressStyle, b.stepProgressStyle),
      tooltipStyle: s(a.tooltipStyle, b.tooltipStyle),
      popoverStyle: s(a.popoverStyle, b.popoverStyle),
      sheetStyle: s(a.sheetStyle, b.sheetStyle),
      bannerStyle: s(a.bannerStyle, b.bannerStyle),
      commandPaletteStyle: s(a.commandPaletteStyle, b.commandPaletteStyle),
      calendarStyle: s(a.calendarStyle, b.calendarStyle),
      pickerStyle: s(a.pickerStyle, b.pickerStyle),
      ratingStyle: s(a.ratingStyle, b.ratingStyle),
      fileUploadStyle: s(a.fileUploadStyle, b.fileUploadStyle),
      disclosureStyle: s(a.disclosureStyle, b.disclosureStyle),
      listGroupStyle: s(a.listGroupStyle, b.listGroupStyle),
      sectionHeaderStyle: s(a.sectionHeaderStyle, b.sectionHeaderStyle),
      badgeStyle: s(a.badgeStyle, b.badgeStyle),
      tagStyle: s(a.tagStyle, b.tagStyle),
      mediaStyle: s(a.mediaStyle, b.mediaStyle),
      descriptionListStyle: s(a.descriptionListStyle, b.descriptionListStyle),
      timelineStyle: s(a.timelineStyle, b.timelineStyle),
      tableStyle: s(a.tableStyle, b.tableStyle),
      dataTableStyle: s(a.dataTableStyle, b.dataTableStyle),
      treeStyle: s(a.treeStyle, b.treeStyle),
      reorderableListStyle: s(a.reorderableListStyle, b.reorderableListStyle),
      swipeActionsStyle: s(a.swipeActionsStyle, b.swipeActionsStyle),
      refreshIndicatorStyle: s(
        a.refreshIndicatorStyle,
        b.refreshIndicatorStyle,
      ),
      scrollAreaStyle: s(a.scrollAreaStyle, b.scrollAreaStyle),
      splitViewStyle: s(a.splitViewStyle, b.splitViewStyle),
      carouselStyle: s(a.carouselStyle, b.carouselStyle),
      chatBubbleStyle: s(a.chatBubbleStyle, b.chatBubbleStyle),
      statusViewStyle: s(a.statusViewStyle, b.statusViewStyle),
      skeletonStyle: s(a.skeletonStyle, b.skeletonStyle),
      meterStyle: s(a.meterStyle, b.meterStyle),
      chartStyle: s(a.chartStyle, b.chartStyle),
      statStyle: s(a.statStyle, b.statStyle),
      swapStyle: s(a.swapStyle, b.swapStyle),
      animatedRowsStyle: s(a.animatedRowsStyle, b.animatedRowsStyle),
      counterStyle: s(a.counterStyle, b.counterStyle),
      arrivingTextStyle: s(a.arrivingTextStyle, b.arrivingTextStyle),
      followEndStyle: s(a.followEndStyle, b.followEndStyle),
      workMarkStyle: s(a.workMarkStyle, b.workMarkStyle),
      codeBlockStyle: s(a.codeBlockStyle, b.codeBlockStyle),
      soundBarsStyle: s(a.soundBarsStyle, b.soundBarsStyle),
      confirmStyle: s(a.confirmStyle, b.confirmStyle),
      mentionsStyle: s(a.mentionsStyle, b.mentionsStyle),
      imageViewerStyle: s(a.imageViewerStyle, b.imageViewerStyle),
      boardStyle: s(a.boardStyle, b.boardStyle),
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    corners,
    device,
    glyphs,
    buttonStyle,
    iconButtonStyle,
    textFieldStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    sliderStyle,
    selectStyle,
    menuStyle,
    tabStyle,
    segmentedStyle,
    chipStyle,
    cardStyle,
    listTileStyle,
    dialogStyle,
    toastStyle,
    progressStyle,
    navigationStyle,
    avatarStyle,
    floatingActionButtonStyle,
    linkStyle,
    toggleGroupStyle,
    toolbarStyle,
    appBarStyle,
    paginationStyle,
    pageDotsStyle,
    stepProgressStyle,
    tooltipStyle,
    popoverStyle,
    sheetStyle,
    bannerStyle,
    commandPaletteStyle,
    calendarStyle,
    pickerStyle,
    ratingStyle,
    fileUploadStyle,
    disclosureStyle,
    listGroupStyle,
    sectionHeaderStyle,
    badgeStyle,
    tagStyle,
    mediaStyle,
    descriptionListStyle,
    timelineStyle,
    tableStyle,
    dataTableStyle,
    treeStyle,
    reorderableListStyle,
    swipeActionsStyle,
    refreshIndicatorStyle,
    scrollAreaStyle,
    splitViewStyle,
    carouselStyle,
    chatBubbleStyle,
    statusViewStyle,
    skeletonStyle,
    meterStyle,
    chartStyle,
    statStyle,
    swapStyle,
    animatedRowsStyle,
    counterStyle,
    arrivingTextStyle,
    followEndStyle,
    workMarkStyle,
    codeBlockStyle,
    soundBarsStyle,
    confirmStyle,
    mentionsStyle,
    imageViewerStyle,
    boardStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is WeThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WeColors>('colors', colors))
      ..add(DiagnosticsProperty<WeCorners>('corners', corners))
      ..add(EnumProperty<WeDevice>('device', device, defaultValue: null));
  }
}

/// Gives the components below it a theme. A [WeApp] has one already.
///
/// {@category Theme}
class WeTheme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const WeTheme({super.key, required this.data, required this.child});

  /// The theme.
  final WeThemeData data;

  /// The widget that gets the theme.
  final Widget child;

  /// The least area that can be pressed: 44 by 44 for touch, 24 by 24 for a
  /// mouse. A smaller component can be pressed next to it too. To change it,
  /// put a `RawTapTargetScope` above the theme:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: WeApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final WeThemeData _fallback = WeThemeData.light();

  /// The theme above [context]; the light one when there is none.
  static WeThemeData of(BuildContext context) => maybeOf(context) ?? _fallback;

  /// The theme above [context]; null when there is none.
  static WeThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WeScope>()?.data;

  /// The icon [glyph] of the theme above [context].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets care mode.
    final named = weOnPlatform(this.data, RawPlatformScope.of(context));
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? weCare(named)
        : named;
    final colors = data.colors;
    final themed = _WeScope(
      given: this.data,
      page: data,
      data: data,
      child: IconTheme(
        data: IconThemeData(
          color: colors.ink,
          size: data.device == WeDevice.desktop ? 20 : 24,
          applyTextScaling: true,
        ),
        child: DefaultSelectionStyle(
          cursorColor: colors.ink,
          selectionColor: colors.ink.withValues(alpha: 0.2),
          child: DefaultTextStyle(
            style: data.textTheme.body,
            child: RawTypefaceScope.merge(
              typefaces: [data.textTheme.typeface],
              child: child,
            ),
          ),
        ),
      ),
    );
    final targets = RawTapTargets.maybeOf(context) ?? tapTargets;
    return RawTapTargetScope(
      // What is made for a finger is as large to press with a mouse.
      targets: this.data.device == WeDevice.mobile
          ? targets.copyWith(pointer: targets.touch)
          : targets,
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<WeThemeData>('data', data));
  }
}

/// The context that a route opened from [context] takes its theme from: outside
/// a coloured component, such as a toast.
BuildContext weThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! _WeScope) return true;
    if (scope.ofPart) from = element;
    return scope.ofPart;
  });
  return from;
}

class _WeScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _WeScope({
    required this.given,
    required this.page,
    required this.data,
    this.ofPart = false,
    required super.child,
  });

  // As the app gave it.
  final WeThemeData given;

  // That, or its stronger form.
  final WeThemeData page;

  // The same, or what it is on a filled piece.
  final WeThemeData data;

  // Whether a part put it round what stands on it.
  final bool ofPart;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      WeTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_WeScope old) =>
      !identical(data, old.data) && data != old.data ||
      !identical(page, old.page) && page != old.page;
}

/// Gives the components in [child] colours that fit a background in [fill] with
/// text in [ink]. Without a [fill] they have those of the page.
class WeOnFill extends StatelessWidget {
  /// Gives [child] colours that fit [fill].
  const WeOnFill({
    super.key,
    required this.fill,
    required this.ink,
    required this.child,
  });

  /// The colour of the background; null when it has none.
  final Color? fill;

  /// The colour of the text on it.
  final Color ink;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_WeScope>();
    final data = scope?.data ?? WeTheme.of(context);
    return _WeScope(
      ofPart: true,
      given: scope?.given ?? data,
      page: scope?.page ?? data,
      data: switch (fill) {
        final fill? => weOnFill(data, fill, ink),
        null => data,
      },
      child: child,
    );
  }
}

/// Gives what [builder] builds the theme of the page, also when it is opened
/// from a coloured component.
class WeOverPage extends StatelessWidget {
  /// Builds with the theme of the page.
  const WeOverPage({super.key, required this.builder});

  /// Builds the content, such as a menu.
  final WidgetBuilder builder;

  /// The theme of the page at [context], for a route that is opened from there.
  static WeThemeData themeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WeScope>()?.page ??
      WeTheme.of(context);

  @override
  Widget build(BuildContext context) {
    final page = themeOf(context);
    final scope = context.dependOnInheritedWidgetOfExactType<_WeScope>();
    return _WeScope(
      ofPart: true,
      given: scope?.given ?? page,
      page: page,
      data: page,
      child: IconTheme(
        data: IconThemeData(
          color: page.colors.ink,
          size: page.device == WeDevice.desktop ? 20 : 24,
          applyTextScaling: true,
        ),
        child: DefaultTextStyle(
          style: page.textTheme.body,
          child: Builder(builder: builder),
        ),
      ),
    );
  }
}
