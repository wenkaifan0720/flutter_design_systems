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
import 'on_fill.dart';
import 'shape.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// The theme of Nothing OS: its colours, its text styles, its corners, its
/// density, and a style for each kind of component.
///
/// ```dart
/// NothingApp(
///   theme: NothingThemeData.light(
///     accent: const Color(0xFF0A7CFF),
///     titles: NothingTitles.plain,
///     // Buttons with small corners, and nothing else.
///     buttonStyle: const NothingStyle(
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
class NothingThemeData with Diagnosticable {
  /// A theme with all values.
  NothingThemeData({
    required this.colors,
    required this.textTheme,
    this.corners = const NothingCorners(),
    this.density,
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
  }) : glyphs = glyphs ?? nothingGlyphs;

  /// The dark theme. [accent] is the accent colour, [typeface] a font of your
  /// own in place of Geist, and [titles] and [figures] are the fonts for the
  /// titles of pages and for large numbers.
  factory NothingThemeData.dark({
    Color? accent,
    RawTypeface? typeface,
    NothingTitles titles = NothingTitles.slab,
    NothingFigures figures = NothingFigures.dots,
    NothingCorners corners = const NothingCorners(),
    NothingDensity? density,
    NothingDevice? device,
    RawGlyphs? glyphs,
    NothingStyle? buttonStyle,
    NothingStyle? iconButtonStyle,
    NothingStyle? textFieldStyle,
    NothingStyle? checkboxStyle,
    NothingStyle? radioStyle,
    NothingStyle? switchStyle,
    NothingStyle? sliderStyle,
    NothingStyle? selectStyle,
    NothingStyle? menuStyle,
    NothingStyle? tabStyle,
    NothingStyle? segmentedStyle,
    NothingStyle? chipStyle,
    NothingStyle? cardStyle,
    NothingStyle? listTileStyle,
    NothingStyle? dialogStyle,
    NothingStyle? toastStyle,
    NothingStyle? progressStyle,
    NothingStyle? navigationStyle,
    NothingStyle? avatarStyle,
    NothingStyle? floatingActionButtonStyle,
    NothingStyle? linkStyle,
    NothingStyle? toggleGroupStyle,
    NothingStyle? toolbarStyle,
    NothingStyle? appBarStyle,
    NothingStyle? paginationStyle,
    NothingStyle? pageDotsStyle,
    NothingStyle? stepProgressStyle,
    NothingStyle? tooltipStyle,
    NothingStyle? popoverStyle,
    NothingStyle? sheetStyle,
    NothingStyle? bannerStyle,
    NothingStyle? commandPaletteStyle,
    NothingStyle? calendarStyle,
    NothingStyle? pickerStyle,
    NothingStyle? ratingStyle,
    NothingStyle? fileUploadStyle,
    NothingStyle? disclosureStyle,
    NothingStyle? listGroupStyle,
    NothingStyle? sectionHeaderStyle,
    NothingStyle? badgeStyle,
    NothingStyle? tagStyle,
    NothingStyle? mediaStyle,
    NothingStyle? descriptionListStyle,
    NothingStyle? timelineStyle,
    NothingStyle? tableStyle,
    NothingStyle? dataTableStyle,
    NothingStyle? treeStyle,
    NothingStyle? reorderableListStyle,
    NothingStyle? swipeActionsStyle,
    NothingStyle? refreshIndicatorStyle,
    NothingStyle? scrollAreaStyle,
    NothingStyle? splitViewStyle,
    NothingStyle? carouselStyle,
    NothingStyle? chatBubbleStyle,
    NothingStyle? statusViewStyle,
    NothingStyle? skeletonStyle,
    NothingStyle? meterStyle,
    NothingStyle? chartStyle,
    NothingStyle? statStyle,
    NothingStyle? swapStyle,
    NothingStyle? animatedRowsStyle,
    NothingStyle? counterStyle,
    NothingStyle? arrivingTextStyle,
    NothingStyle? followEndStyle,
    NothingStyle? workMarkStyle,
    NothingStyle? codeBlockStyle,
    NothingStyle? soundBarsStyle,
    NothingStyle? confirmStyle,
    NothingStyle? mentionsStyle,
    NothingStyle? imageViewerStyle,
    NothingStyle? boardStyle,
  }) => NothingThemeData(
    colors: accent == null
        ? NothingColors.dark
        : NothingColors.dark.withAccent(accent),
    textTheme: NothingTextTheme.from(
      NothingColors.dark,
      typeface: typeface,
      titles: titles,
      figures: figures,
    ),
    corners: corners,
    density: density,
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

  /// The light theme, with the same values as [NothingThemeData.dark].
  factory NothingThemeData.light({
    Color? accent,
    RawTypeface? typeface,
    NothingTitles titles = NothingTitles.slab,
    NothingFigures figures = NothingFigures.dots,
    NothingCorners corners = const NothingCorners(),
    NothingDensity? density,
    NothingDevice? device,
    RawGlyphs? glyphs,
    NothingStyle? buttonStyle,
    NothingStyle? iconButtonStyle,
    NothingStyle? textFieldStyle,
    NothingStyle? checkboxStyle,
    NothingStyle? radioStyle,
    NothingStyle? switchStyle,
    NothingStyle? sliderStyle,
    NothingStyle? selectStyle,
    NothingStyle? menuStyle,
    NothingStyle? tabStyle,
    NothingStyle? segmentedStyle,
    NothingStyle? chipStyle,
    NothingStyle? cardStyle,
    NothingStyle? listTileStyle,
    NothingStyle? dialogStyle,
    NothingStyle? toastStyle,
    NothingStyle? progressStyle,
    NothingStyle? navigationStyle,
    NothingStyle? avatarStyle,
    NothingStyle? floatingActionButtonStyle,
    NothingStyle? linkStyle,
    NothingStyle? toggleGroupStyle,
    NothingStyle? toolbarStyle,
    NothingStyle? appBarStyle,
    NothingStyle? paginationStyle,
    NothingStyle? pageDotsStyle,
    NothingStyle? stepProgressStyle,
    NothingStyle? tooltipStyle,
    NothingStyle? popoverStyle,
    NothingStyle? sheetStyle,
    NothingStyle? bannerStyle,
    NothingStyle? commandPaletteStyle,
    NothingStyle? calendarStyle,
    NothingStyle? pickerStyle,
    NothingStyle? ratingStyle,
    NothingStyle? fileUploadStyle,
    NothingStyle? disclosureStyle,
    NothingStyle? listGroupStyle,
    NothingStyle? sectionHeaderStyle,
    NothingStyle? badgeStyle,
    NothingStyle? tagStyle,
    NothingStyle? mediaStyle,
    NothingStyle? descriptionListStyle,
    NothingStyle? timelineStyle,
    NothingStyle? tableStyle,
    NothingStyle? dataTableStyle,
    NothingStyle? treeStyle,
    NothingStyle? reorderableListStyle,
    NothingStyle? swipeActionsStyle,
    NothingStyle? refreshIndicatorStyle,
    NothingStyle? scrollAreaStyle,
    NothingStyle? splitViewStyle,
    NothingStyle? carouselStyle,
    NothingStyle? chatBubbleStyle,
    NothingStyle? statusViewStyle,
    NothingStyle? skeletonStyle,
    NothingStyle? meterStyle,
    NothingStyle? chartStyle,
    NothingStyle? statStyle,
    NothingStyle? swapStyle,
    NothingStyle? animatedRowsStyle,
    NothingStyle? counterStyle,
    NothingStyle? arrivingTextStyle,
    NothingStyle? followEndStyle,
    NothingStyle? workMarkStyle,
    NothingStyle? codeBlockStyle,
    NothingStyle? soundBarsStyle,
    NothingStyle? confirmStyle,
    NothingStyle? mentionsStyle,
    NothingStyle? imageViewerStyle,
    NothingStyle? boardStyle,
  }) => NothingThemeData(
    colors: accent == null
        ? NothingColors.light
        : NothingColors.light.withAccent(accent),
    textTheme: NothingTextTheme.from(
      NothingColors.light,
      typeface: typeface,
      titles: titles,
      figures: figures,
    ),
    corners: corners,
    density: density,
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
  final NothingColors colors;

  /// The text styles.
  final NothingTextTheme textTheme;

  /// The corners.
  final NothingCorners corners;

  /// How large the components are, whatever the [device]. When null, it is that
  /// of the [device].
  final NothingDensity? density;

  /// The device that the components are made for: [NothingDevice.desktop] or
  /// [NothingDevice.mobile]. When null, it is the one that the app runs on.
  final NothingDevice? device;

  /// The icons that ui_core's widgets show.
  final RawGlyphs glyphs;

  /// The default style of every [NothingButton].
  final NothingStyle? buttonStyle;

  /// The default style of every [NothingIconButton].
  final NothingStyle? iconButtonStyle;

  /// The default style of every [NothingTextField].
  final NothingStyle? textFieldStyle;

  /// The default style of every [NothingCheckbox].
  final NothingStyle? checkboxStyle;

  /// The default style of every [NothingRadio].
  final NothingStyle? radioStyle;

  /// The default style of every [NothingSwitch].
  final NothingStyle? switchStyle;

  /// The default style of every [NothingSlider].
  final NothingStyle? sliderStyle;

  /// The default style of the field of every [NothingSelect].
  final NothingStyle? selectStyle;

  /// The default style of every menu, of [NothingMenu] and [NothingSelect].
  final NothingStyle? menuStyle;

  /// The default style of every [NothingTabBar].
  final NothingStyle? tabStyle;

  /// The default style of every [NothingSegmentedButton].
  final NothingStyle? segmentedStyle;

  /// The default style of every [NothingChip].
  final NothingStyle? chipStyle;

  /// The default style of every [NothingCard].
  final NothingStyle? cardStyle;

  /// The default style of every [NothingListTile].
  final NothingStyle? listTileStyle;

  /// The default style of every [NothingDialog].
  final NothingStyle? dialogStyle;

  /// The default style of every toast.
  final NothingStyle? toastStyle;

  /// The default style of [NothingProgressBar] and [NothingSpinner].
  final NothingStyle? progressStyle;

  /// The default style of the navigation of every [NothingScaffold].
  final NothingStyle? navigationStyle;

  /// The default style of every [NothingAvatar].
  final NothingStyle? avatarStyle;

  /// The default style of every [NothingSwap]. Uses only [RawStyle.motion].
  final NothingStyle? swapStyle;

  /// The default style of every [NothingAnimatedRows]. Uses only
  /// [RawStyle.motion].
  final NothingStyle? animatedRowsStyle;

  /// The default style of every [NothingCounter]. Uses only [RawStyle.motion].
  final NothingStyle? counterStyle;

  /// The default style of every [NothingArrivingText].
  final NothingStyle? arrivingTextStyle;

  /// The default style of the button of every [NothingFollowEnd].
  final NothingStyle? followEndStyle;

  /// The default style of every [NothingWorkMark].
  final NothingStyle? workMarkStyle;

  /// The default style of every [NothingCodeBlock].
  final NothingStyle? codeBlockStyle;

  /// The default style of every [NothingSoundBars].
  final NothingStyle? soundBarsStyle;

  /// The default style of [NothingSlideToConfirm] and [NothingHoldToConfirm].
  final NothingStyle? confirmStyle;

  /// The default style of every [NothingMentions], over [menuStyle].
  final NothingStyle? mentionsStyle;

  /// The default style of the buttons in the image viewer.
  final NothingStyle? imageViewerStyle;

  /// The default style of the cards of every [NothingBoard].
  final NothingStyle? boardStyle;

  /// The default style of [NothingDisclosure] and [NothingAccordion].
  final NothingStyle? disclosureStyle;

  /// The default style of every [NothingListGroup].
  final NothingStyle? listGroupStyle;

  /// The default style of every [NothingSectionHeader].
  final NothingStyle? sectionHeaderStyle;

  /// The default style of every [NothingBadge].
  final NothingStyle? badgeStyle;

  /// The default style of every [NothingTag].
  final NothingStyle? tagStyle;

  /// The default style of every [NothingMedia].
  final NothingStyle? mediaStyle;

  /// The default style of every [NothingDescriptionList].
  final NothingStyle? descriptionListStyle;

  /// The default style of every [NothingTimeline].
  final NothingStyle? timelineStyle;

  /// The default style of every [NothingTable].
  final NothingStyle? tableStyle;

  /// The default style of every [NothingDataTable].
  final NothingStyle? dataTableStyle;

  /// The default style of every [NothingTree].
  final NothingStyle? treeStyle;

  /// The default style of every [NothingReorderableList].
  final NothingStyle? reorderableListStyle;

  /// The default style of every [NothingSwipeActions].
  final NothingStyle? swipeActionsStyle;

  /// The default style of every [NothingRefreshIndicator].
  final NothingStyle? refreshIndicatorStyle;

  /// The default style of every [NothingScrollArea].
  final NothingStyle? scrollAreaStyle;

  /// The default style of every [NothingSplitView].
  final NothingStyle? splitViewStyle;

  /// The default style of every [NothingCarousel].
  final NothingStyle? carouselStyle;

  /// The default style of every [NothingChatBubble].
  final NothingStyle? chatBubbleStyle;

  /// The default style of every [NothingStatusView].
  final NothingStyle? statusViewStyle;

  /// The default style of every [NothingSkeleton].
  final NothingStyle? skeletonStyle;

  /// The default style of every [NothingMeter].
  final NothingStyle? meterStyle;

  /// The default style of every chart, and of [NothingGauge], [NothingHeatmap]
  /// and [NothingSparkline].
  final NothingStyle? chartStyle;

  /// The default style of every [NothingStat].
  final NothingStyle? statStyle;

  /// The default style of every [NothingFloatingActionButton].
  final NothingStyle? floatingActionButtonStyle;

  /// The default style of [NothingLink] and [NothingBreadcrumb].
  final NothingStyle? linkStyle;

  /// The default style of every [NothingToggleGroup].
  final NothingStyle? toggleGroupStyle;

  /// The default style of every [NothingToolbar].
  final NothingStyle? toolbarStyle;

  /// The default style of every [NothingAppBar].
  final NothingStyle? appBarStyle;

  /// The default style of every [NothingPagination].
  final NothingStyle? paginationStyle;

  /// The default style of every [NothingPageDots].
  final NothingStyle? pageDotsStyle;

  /// The default style of every [NothingStepProgress].
  final NothingStyle? stepProgressStyle;

  /// The default style of every [NothingTooltip].
  final NothingStyle? tooltipStyle;

  /// The default style of [NothingPopover], [NothingHoverCard] and
  /// [NothingTour].
  final NothingStyle? popoverStyle;

  /// The default style of [NothingSheet], [NothingSideSheet] and
  /// [NothingActionSheet].
  final NothingStyle? sheetStyle;

  /// The default style of every [NothingBanner].
  final NothingStyle? bannerStyle;

  /// The default style of every [NothingCommandPalette].
  final NothingStyle? commandPaletteStyle;

  /// The default style of every [NothingCalendar].
  final NothingStyle? calendarStyle;

  /// The default style of [NothingRulerPicker], [NothingDialPicker] and
  /// [NothingWheelPicker].
  final NothingStyle? pickerStyle;

  /// The default style of every [NothingRating].
  final NothingStyle? ratingStyle;

  /// The default style of every [NothingFileUpload].
  final NothingStyle? fileUploadStyle;

  /// Whether it is a dark theme.
  bool get isDark => colors.isDark;

  /// A copy with the given values replaced. New [colors] without a [textTheme]
  /// change only the colours of the text.
  NothingThemeData copyWith({
    NothingColors? colors,
    NothingTextTheme? textTheme,
    NothingCorners? corners,
    NothingDensity? density,
    NothingDevice? device,
    RawGlyphs? glyphs,
    NothingStyle? buttonStyle,
    NothingStyle? iconButtonStyle,
    NothingStyle? textFieldStyle,
    NothingStyle? checkboxStyle,
    NothingStyle? radioStyle,
    NothingStyle? switchStyle,
    NothingStyle? sliderStyle,
    NothingStyle? selectStyle,
    NothingStyle? menuStyle,
    NothingStyle? tabStyle,
    NothingStyle? segmentedStyle,
    NothingStyle? chipStyle,
    NothingStyle? cardStyle,
    NothingStyle? listTileStyle,
    NothingStyle? dialogStyle,
    NothingStyle? toastStyle,
    NothingStyle? progressStyle,
    NothingStyle? navigationStyle,
    NothingStyle? avatarStyle,
    NothingStyle? floatingActionButtonStyle,
    NothingStyle? linkStyle,
    NothingStyle? toggleGroupStyle,
    NothingStyle? toolbarStyle,
    NothingStyle? appBarStyle,
    NothingStyle? paginationStyle,
    NothingStyle? pageDotsStyle,
    NothingStyle? stepProgressStyle,
    NothingStyle? tooltipStyle,
    NothingStyle? popoverStyle,
    NothingStyle? sheetStyle,
    NothingStyle? bannerStyle,
    NothingStyle? commandPaletteStyle,
    NothingStyle? calendarStyle,
    NothingStyle? pickerStyle,
    NothingStyle? ratingStyle,
    NothingStyle? fileUploadStyle,
    NothingStyle? disclosureStyle,
    NothingStyle? listGroupStyle,
    NothingStyle? sectionHeaderStyle,
    NothingStyle? badgeStyle,
    NothingStyle? tagStyle,
    NothingStyle? mediaStyle,
    NothingStyle? descriptionListStyle,
    NothingStyle? timelineStyle,
    NothingStyle? tableStyle,
    NothingStyle? dataTableStyle,
    NothingStyle? treeStyle,
    NothingStyle? reorderableListStyle,
    NothingStyle? swipeActionsStyle,
    NothingStyle? refreshIndicatorStyle,
    NothingStyle? scrollAreaStyle,
    NothingStyle? splitViewStyle,
    NothingStyle? carouselStyle,
    NothingStyle? chatBubbleStyle,
    NothingStyle? statusViewStyle,
    NothingStyle? skeletonStyle,
    NothingStyle? meterStyle,
    NothingStyle? chartStyle,
    NothingStyle? statStyle,
    NothingStyle? swapStyle,
    NothingStyle? animatedRowsStyle,
    NothingStyle? counterStyle,
    NothingStyle? arrivingTextStyle,
    NothingStyle? followEndStyle,
    NothingStyle? workMarkStyle,
    NothingStyle? codeBlockStyle,
    NothingStyle? soundBarsStyle,
    NothingStyle? confirmStyle,
    NothingStyle? mentionsStyle,
    NothingStyle? imageViewerStyle,
    NothingStyle? boardStyle,
  }) => NothingThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : nothingRecolored(this.textTheme, this.colors, colors)),
    corners: corners ?? this.corners,
    density: density ?? this.density,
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

  /// Between [a] and [b] at [t].
  static NothingThemeData lerp(
    NothingThemeData a,
    NothingThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    NothingStyle? s(NothingStyle? x, NothingStyle? y) => RawStyle.lerp(x, y, t);
    return NothingThemeData(
      colors: NothingColors.lerp(a.colors, b.colors, t),
      textTheme: NothingTextTheme.lerp(a.textTheme, b.textTheme, t),
      corners: NothingCorners.lerp(a.corners, b.corners, t),
      density: near.density,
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
    density,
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
      other is NothingThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<NothingColors>('colors', colors))
      ..add(DiagnosticsProperty<NothingCorners>('corners', corners))
      ..add(
        EnumProperty<NothingDensity>('density', density, defaultValue: null),
      )
      ..add(EnumProperty<NothingDevice>('device', device, defaultValue: null));
  }
}

/// Sets the theme of Nothing OS for [child].
///
/// {@category Theme}
class NothingTheme extends StatelessWidget {
  /// The theme [data] for [child].
  const NothingTheme({super.key, required this.data, required this.child});

  /// The theme.
  final NothingThemeData data;

  /// What has this theme.
  final Widget child;

  /// The smallest area that can be pressed: 40 by 36 for a finger, and 24 by 24
  /// for a mouse. For another size, put a `RawTapTargetScope` around the
  /// [NothingTheme]:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: NothingApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size(40, 36));

  static final NothingThemeData _fallback = NothingThemeData.light();

  /// The nearest theme, or the light one if there is none.
  static NothingThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The nearest theme, or null.
  static NothingThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NothingScope>()?.data;

  /// The icon that the theme of [context] has for [glyph].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final sized = nothingAt(
      this.data,
      this.data.density ??
          this.data.device?.density ??
          NothingDensity.of(context),
    );
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? nothingStrong(sized)
        : sized;
    final colors = data.colors;
    final themed = _NothingScope(
      given: this.data,
      page: data,
      data: data,
      child: IconTheme(
        data: IconThemeData(
          color: colors.ink,
          size: 24,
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
      targets: this.data.device == NothingDevice.mobile
          ? targets.copyWith(pointer: targets.touch)
          : targets,
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<NothingThemeData>('data', data));
  }
}

/// The context from which a route takes its theme, outside of a filled
/// component that changes it.
BuildContext nothingThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! _NothingScope) return true;
    if (scope.ofPart) from = element;
    return scope.ofPart;
  });
  return from;
}

class _NothingScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _NothingScope({
    required this.given,
    required this.page,
    required this.data,
    this.ofPart = false,
    required super.child,
  });

  // As the app gave it.
  final NothingThemeData given;

  // That, or its stronger form.
  final NothingThemeData page;

  // The same, or what it is on a filled piece.
  final NothingThemeData data;

  // Whether a part put it round what stands on it.
  final bool ofPart;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      NothingTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_NothingScope old) =>
      !identical(data, old.data) && data != old.data ||
      !identical(page, old.page) && page != old.page;
}

/// Gives [child] the colours for being on something filled with [fill], such as
/// a chosen row. Without a [fill] they are those of the page.
class NothingOnFill extends StatelessWidget {
  /// [child] on something filled with [fill].
  const NothingOnFill({
    super.key,
    required this.fill,
    required this.ink,
    required this.child,
  });

  /// The background; null for none.
  final Color? fill;

  /// The colour of the text on it.
  final Color ink;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_NothingScope>();
    final data = scope?.data ?? NothingTheme.of(context);
    return _NothingScope(
      ofPart: true,
      given: scope?.given ?? data,
      page: scope?.page ?? data,
      data: switch (fill) {
        final fill? => nothingOnFill(data, fill, ink),
        null => data,
      },
      child: child,
    );
  }
}

/// Gives [builder] the theme of the page, for something that opens above it
/// from a filled component.
class NothingOverPage extends StatelessWidget {
  /// Builds with the theme of the page.
  const NothingOverPage({super.key, required this.builder});

  /// Builds what is above the page.
  final WidgetBuilder builder;

  /// The theme of the page at [context].
  static NothingThemeData themeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NothingScope>()?.page ??
      NothingTheme.of(context);

  @override
  Widget build(BuildContext context) {
    final page = themeOf(context);
    final scope = context.dependOnInheritedWidgetOfExactType<_NothingScope>();
    return _NothingScope(
      ofPart: true,
      given: scope?.given ?? page,
      page: page,
      data: page,
      child: IconTheme(
        data: IconThemeData(
          color: page.colors.ink,
          size: 24,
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
