import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/lights.dart';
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
import 'effects.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// The theme of Northern Lights: its colours, its light, its text styles, and a
/// style for each kind of component.
///
/// ```dart
/// AuroraApp(
///   theme: AuroraThemeData.light(),
///   darkTheme: AuroraThemeData.dark(
///     // Half the light in the whole app, and none on its switches.
///     effects: AuroraEffects.quiet,
///     switchStyle: AuroraEffects.plain.asStyle(),
///   ),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AuroraThemeData with Diagnosticable {
  /// A theme with all values.
  AuroraThemeData({
    required this.colors,
    required this.textTheme,
    this.lights = AuroraLights.boreal,
    this.effects = AuroraEffects.full,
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
  }) : glyphs = glyphs ?? auroraGlyphs;

  /// The dark theme.
  factory AuroraThemeData.dark({
    AuroraLights lights = AuroraLights.boreal,
    AuroraEffects effects = AuroraEffects.full,
    AuroraDevice? device,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    AuroraStyle? buttonStyle,
    AuroraStyle? iconButtonStyle,
    AuroraStyle? textFieldStyle,
    AuroraStyle? checkboxStyle,
    AuroraStyle? radioStyle,
    AuroraStyle? switchStyle,
    AuroraStyle? sliderStyle,
    AuroraStyle? selectStyle,
    AuroraStyle? menuStyle,
    AuroraStyle? tabStyle,
    AuroraStyle? segmentedStyle,
    AuroraStyle? chipStyle,
    AuroraStyle? cardStyle,
    AuroraStyle? listTileStyle,
    AuroraStyle? dialogStyle,
    AuroraStyle? toastStyle,
    AuroraStyle? progressStyle,
    AuroraStyle? navigationStyle,
    AuroraStyle? avatarStyle,
    AuroraStyle? floatingActionButtonStyle,
    AuroraStyle? linkStyle,
    AuroraStyle? toggleGroupStyle,
    AuroraStyle? toolbarStyle,
    AuroraStyle? appBarStyle,
    AuroraStyle? paginationStyle,
    AuroraStyle? pageDotsStyle,
    AuroraStyle? stepProgressStyle,
    AuroraStyle? tooltipStyle,
    AuroraStyle? popoverStyle,
    AuroraStyle? sheetStyle,
    AuroraStyle? bannerStyle,
    AuroraStyle? commandPaletteStyle,
    AuroraStyle? calendarStyle,
    AuroraStyle? pickerStyle,
    AuroraStyle? ratingStyle,
    AuroraStyle? fileUploadStyle,
    AuroraStyle? disclosureStyle,
    AuroraStyle? listGroupStyle,
    AuroraStyle? sectionHeaderStyle,
    AuroraStyle? badgeStyle,
    AuroraStyle? tagStyle,
    AuroraStyle? mediaStyle,
    AuroraStyle? descriptionListStyle,
    AuroraStyle? timelineStyle,
    AuroraStyle? tableStyle,
    AuroraStyle? dataTableStyle,
    AuroraStyle? treeStyle,
    AuroraStyle? reorderableListStyle,
    AuroraStyle? swipeActionsStyle,
    AuroraStyle? refreshIndicatorStyle,
    AuroraStyle? scrollAreaStyle,
    AuroraStyle? splitViewStyle,
    AuroraStyle? carouselStyle,
    AuroraStyle? chatBubbleStyle,
    AuroraStyle? statusViewStyle,
    AuroraStyle? skeletonStyle,
    AuroraStyle? meterStyle,
    AuroraStyle? chartStyle,
    AuroraStyle? statStyle,
    AuroraStyle? swapStyle,
    AuroraStyle? animatedRowsStyle,
    AuroraStyle? counterStyle,
    AuroraStyle? arrivingTextStyle,
    AuroraStyle? followEndStyle,
    AuroraStyle? workMarkStyle,
    AuroraStyle? codeBlockStyle,
    AuroraStyle? soundBarsStyle,
    AuroraStyle? confirmStyle,
    AuroraStyle? mentionsStyle,
    AuroraStyle? imageViewerStyle,
    AuroraStyle? boardStyle,
  }) => AuroraThemeData(
    colors: AuroraColors.dark,
    textTheme: AuroraTextTheme.from(AuroraColors.dark, typeface: typeface),
    lights: lights,
    effects: effects,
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
  factory AuroraThemeData.light({
    AuroraLights lights = AuroraLights.boreal,
    AuroraEffects effects = AuroraEffects.full,
    AuroraDevice? device,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    AuroraStyle? buttonStyle,
    AuroraStyle? iconButtonStyle,
    AuroraStyle? textFieldStyle,
    AuroraStyle? checkboxStyle,
    AuroraStyle? radioStyle,
    AuroraStyle? switchStyle,
    AuroraStyle? sliderStyle,
    AuroraStyle? selectStyle,
    AuroraStyle? menuStyle,
    AuroraStyle? tabStyle,
    AuroraStyle? segmentedStyle,
    AuroraStyle? chipStyle,
    AuroraStyle? cardStyle,
    AuroraStyle? listTileStyle,
    AuroraStyle? dialogStyle,
    AuroraStyle? toastStyle,
    AuroraStyle? progressStyle,
    AuroraStyle? navigationStyle,
    AuroraStyle? avatarStyle,
    AuroraStyle? floatingActionButtonStyle,
    AuroraStyle? linkStyle,
    AuroraStyle? toggleGroupStyle,
    AuroraStyle? toolbarStyle,
    AuroraStyle? appBarStyle,
    AuroraStyle? paginationStyle,
    AuroraStyle? pageDotsStyle,
    AuroraStyle? stepProgressStyle,
    AuroraStyle? tooltipStyle,
    AuroraStyle? popoverStyle,
    AuroraStyle? sheetStyle,
    AuroraStyle? bannerStyle,
    AuroraStyle? commandPaletteStyle,
    AuroraStyle? calendarStyle,
    AuroraStyle? pickerStyle,
    AuroraStyle? ratingStyle,
    AuroraStyle? fileUploadStyle,
    AuroraStyle? disclosureStyle,
    AuroraStyle? listGroupStyle,
    AuroraStyle? sectionHeaderStyle,
    AuroraStyle? badgeStyle,
    AuroraStyle? tagStyle,
    AuroraStyle? mediaStyle,
    AuroraStyle? descriptionListStyle,
    AuroraStyle? timelineStyle,
    AuroraStyle? tableStyle,
    AuroraStyle? dataTableStyle,
    AuroraStyle? treeStyle,
    AuroraStyle? reorderableListStyle,
    AuroraStyle? swipeActionsStyle,
    AuroraStyle? refreshIndicatorStyle,
    AuroraStyle? scrollAreaStyle,
    AuroraStyle? splitViewStyle,
    AuroraStyle? carouselStyle,
    AuroraStyle? chatBubbleStyle,
    AuroraStyle? statusViewStyle,
    AuroraStyle? skeletonStyle,
    AuroraStyle? meterStyle,
    AuroraStyle? chartStyle,
    AuroraStyle? statStyle,
    AuroraStyle? swapStyle,
    AuroraStyle? animatedRowsStyle,
    AuroraStyle? counterStyle,
    AuroraStyle? arrivingTextStyle,
    AuroraStyle? followEndStyle,
    AuroraStyle? workMarkStyle,
    AuroraStyle? codeBlockStyle,
    AuroraStyle? soundBarsStyle,
    AuroraStyle? confirmStyle,
    AuroraStyle? mentionsStyle,
    AuroraStyle? imageViewerStyle,
    AuroraStyle? boardStyle,
  }) => AuroraThemeData(
    colors: AuroraColors.light,
    textTheme: AuroraTextTheme.from(AuroraColors.light, typeface: typeface),
    lights: lights,
    effects: effects,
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

  /// The colours without the light.
  final AuroraColors colors;

  /// The text styles.
  final AuroraTextTheme textTheme;

  /// The eight colours of the light.
  final AuroraLights lights;

  /// The settings of the light. A value of null is that of
  /// [AuroraEffects.full].
  final AuroraEffects effects;

  /// The device that the components are made for: [AuroraDevice.desktop] or
  /// [AuroraDevice.mobile]. When null, it is the one that the app runs on.
  final AuroraDevice? device;

  /// The icons that ui_core's widgets show.
  final RawGlyphs glyphs;

  /// The default style of every [AuroraButton].
  final AuroraStyle? buttonStyle;

  /// The default style of every [AuroraIconButton].
  final AuroraStyle? iconButtonStyle;

  /// The default style of every [AuroraTextField].
  final AuroraStyle? textFieldStyle;

  /// The default style of every [AuroraCheckbox].
  final AuroraStyle? checkboxStyle;

  /// The default style of every [AuroraRadio].
  final AuroraStyle? radioStyle;

  /// The default style of every [AuroraSwitch].
  final AuroraStyle? switchStyle;

  /// The default style of every [AuroraSlider].
  final AuroraStyle? sliderStyle;

  /// The default style of the field of every [AuroraSelect].
  final AuroraStyle? selectStyle;

  /// The default style of every menu, of [AuroraMenu] and [AuroraSelect].
  final AuroraStyle? menuStyle;

  /// The default style of every [AuroraTabBar].
  final AuroraStyle? tabStyle;

  /// The default style of every [AuroraSegmentedButton].
  final AuroraStyle? segmentedStyle;

  /// The default style of every [AuroraChip].
  final AuroraStyle? chipStyle;

  /// The default style of every [AuroraCard].
  final AuroraStyle? cardStyle;

  /// The default style of every [AuroraListTile].
  final AuroraStyle? listTileStyle;

  /// The default style of every [AuroraDialog].
  final AuroraStyle? dialogStyle;

  /// The default style of every toast.
  final AuroraStyle? toastStyle;

  /// The default style of [AuroraProgressBar] and [AuroraSpinner].
  final AuroraStyle? progressStyle;

  /// The default style of the navigation of every [AuroraScaffold].
  final AuroraStyle? navigationStyle;

  /// The default style of every [AuroraAvatar].
  final AuroraStyle? avatarStyle;

  /// The default style of every [AuroraSwap]. Uses only [RawStyle.motion].
  final AuroraStyle? swapStyle;

  /// The default style of every [AuroraAnimatedRows]. Uses only
  /// [RawStyle.motion].
  final AuroraStyle? animatedRowsStyle;

  /// The default style of every [AuroraCounter]. Uses only [RawStyle.motion].
  final AuroraStyle? counterStyle;

  /// The default style of every [AuroraArrivingText].
  final AuroraStyle? arrivingTextStyle;

  /// The default style of the button of every [AuroraFollowEnd].
  final AuroraStyle? followEndStyle;

  /// The default style of every [AuroraWorkMark].
  final AuroraStyle? workMarkStyle;

  /// The default style of every [AuroraCodeBlock].
  final AuroraStyle? codeBlockStyle;

  /// The default style of every [AuroraSoundBars].
  final AuroraStyle? soundBarsStyle;

  /// The default style of [AuroraSlideToConfirm] and [AuroraHoldToConfirm].
  final AuroraStyle? confirmStyle;

  /// The default style of every [AuroraMentions], over [menuStyle].
  final AuroraStyle? mentionsStyle;

  /// The default style of the buttons in the image viewer.
  final AuroraStyle? imageViewerStyle;

  /// The default style of the cards of every [AuroraBoard].
  final AuroraStyle? boardStyle;

  /// The default style of [AuroraDisclosure] and [AuroraAccordion].
  final AuroraStyle? disclosureStyle;

  /// The default style of every [AuroraListGroup].
  final AuroraStyle? listGroupStyle;

  /// The default style of every [AuroraSectionHeader].
  final AuroraStyle? sectionHeaderStyle;

  /// The default style of every [AuroraBadge].
  final AuroraStyle? badgeStyle;

  /// The default style of every [AuroraTag].
  final AuroraStyle? tagStyle;

  /// The default style of every [AuroraMedia].
  final AuroraStyle? mediaStyle;

  /// The default style of every [AuroraDescriptionList].
  final AuroraStyle? descriptionListStyle;

  /// The default style of every [AuroraTimeline].
  final AuroraStyle? timelineStyle;

  /// The default style of every [AuroraTable].
  final AuroraStyle? tableStyle;

  /// The default style of every [AuroraDataTable].
  final AuroraStyle? dataTableStyle;

  /// The default style of every [AuroraTree].
  final AuroraStyle? treeStyle;

  /// The default style of every [AuroraReorderableList].
  final AuroraStyle? reorderableListStyle;

  /// The default style of every [AuroraSwipeActions].
  final AuroraStyle? swipeActionsStyle;

  /// The default style of every [AuroraRefreshIndicator].
  final AuroraStyle? refreshIndicatorStyle;

  /// The default style of every [AuroraScrollArea].
  final AuroraStyle? scrollAreaStyle;

  /// The default style of every [AuroraSplitView].
  final AuroraStyle? splitViewStyle;

  /// The default style of every [AuroraCarousel].
  final AuroraStyle? carouselStyle;

  /// The default style of every [AuroraChatBubble].
  final AuroraStyle? chatBubbleStyle;

  /// The default style of every [AuroraStatusView].
  final AuroraStyle? statusViewStyle;

  /// The default style of every [AuroraSkeleton].
  final AuroraStyle? skeletonStyle;

  /// The default style of every [AuroraMeter].
  final AuroraStyle? meterStyle;

  /// The default style of every chart, and of [AuroraGauge], [AuroraHeatmap]
  /// and [AuroraSparkline].
  final AuroraStyle? chartStyle;

  /// The default style of every [AuroraStat].
  final AuroraStyle? statStyle;

  /// The default style of every [AuroraFloatingActionButton].
  final AuroraStyle? floatingActionButtonStyle;

  /// The default style of [AuroraLink] and [AuroraBreadcrumb].
  final AuroraStyle? linkStyle;

  /// The default style of every [AuroraToggleGroup].
  final AuroraStyle? toggleGroupStyle;

  /// The default style of every [AuroraToolbar].
  final AuroraStyle? toolbarStyle;

  /// The default style of every [AuroraAppBar].
  final AuroraStyle? appBarStyle;

  /// The default style of every [AuroraPagination].
  final AuroraStyle? paginationStyle;

  /// The default style of every [AuroraPageDots].
  final AuroraStyle? pageDotsStyle;

  /// The default style of every [AuroraStepProgress].
  final AuroraStyle? stepProgressStyle;

  /// The default style of every [AuroraTooltip].
  final AuroraStyle? tooltipStyle;

  /// The default style of [AuroraPopover], [AuroraHoverCard] and [AuroraTour].
  final AuroraStyle? popoverStyle;

  /// The default style of [AuroraSheet], [AuroraSideSheet] and
  /// [AuroraActionSheet].
  final AuroraStyle? sheetStyle;

  /// The default style of every [AuroraBanner].
  final AuroraStyle? bannerStyle;

  /// The default style of every [AuroraCommandPalette].
  final AuroraStyle? commandPaletteStyle;

  /// The default style of every [AuroraCalendar].
  final AuroraStyle? calendarStyle;

  /// The default style of [AuroraRulerPicker], [AuroraDialPicker] and
  /// [AuroraWheelPicker].
  final AuroraStyle? pickerStyle;

  /// The default style of every [AuroraRating].
  final AuroraStyle? ratingStyle;

  /// The default style of every [AuroraFileUpload].
  final AuroraStyle? fileUploadStyle;

  /// Whether it is a dark theme.
  bool get isDark => colors.isDark;

  /// A copy with the given values replaced. New [colors] without a [textTheme]
  /// change only the colours of the text.
  AuroraThemeData copyWith({
    AuroraColors? colors,
    AuroraTextTheme? textTheme,
    AuroraLights? lights,
    AuroraEffects? effects,
    AuroraDevice? device,
    RawGlyphs? glyphs,
    AuroraStyle? buttonStyle,
    AuroraStyle? iconButtonStyle,
    AuroraStyle? textFieldStyle,
    AuroraStyle? checkboxStyle,
    AuroraStyle? radioStyle,
    AuroraStyle? switchStyle,
    AuroraStyle? sliderStyle,
    AuroraStyle? selectStyle,
    AuroraStyle? menuStyle,
    AuroraStyle? tabStyle,
    AuroraStyle? segmentedStyle,
    AuroraStyle? chipStyle,
    AuroraStyle? cardStyle,
    AuroraStyle? listTileStyle,
    AuroraStyle? dialogStyle,
    AuroraStyle? toastStyle,
    AuroraStyle? progressStyle,
    AuroraStyle? navigationStyle,
    AuroraStyle? avatarStyle,
    AuroraStyle? floatingActionButtonStyle,
    AuroraStyle? linkStyle,
    AuroraStyle? toggleGroupStyle,
    AuroraStyle? toolbarStyle,
    AuroraStyle? appBarStyle,
    AuroraStyle? paginationStyle,
    AuroraStyle? pageDotsStyle,
    AuroraStyle? stepProgressStyle,
    AuroraStyle? tooltipStyle,
    AuroraStyle? popoverStyle,
    AuroraStyle? sheetStyle,
    AuroraStyle? bannerStyle,
    AuroraStyle? commandPaletteStyle,
    AuroraStyle? calendarStyle,
    AuroraStyle? pickerStyle,
    AuroraStyle? ratingStyle,
    AuroraStyle? fileUploadStyle,
    AuroraStyle? disclosureStyle,
    AuroraStyle? listGroupStyle,
    AuroraStyle? sectionHeaderStyle,
    AuroraStyle? badgeStyle,
    AuroraStyle? tagStyle,
    AuroraStyle? mediaStyle,
    AuroraStyle? descriptionListStyle,
    AuroraStyle? timelineStyle,
    AuroraStyle? tableStyle,
    AuroraStyle? dataTableStyle,
    AuroraStyle? treeStyle,
    AuroraStyle? reorderableListStyle,
    AuroraStyle? swipeActionsStyle,
    AuroraStyle? refreshIndicatorStyle,
    AuroraStyle? scrollAreaStyle,
    AuroraStyle? splitViewStyle,
    AuroraStyle? carouselStyle,
    AuroraStyle? chatBubbleStyle,
    AuroraStyle? statusViewStyle,
    AuroraStyle? skeletonStyle,
    AuroraStyle? meterStyle,
    AuroraStyle? chartStyle,
    AuroraStyle? statStyle,
    AuroraStyle? swapStyle,
    AuroraStyle? animatedRowsStyle,
    AuroraStyle? counterStyle,
    AuroraStyle? arrivingTextStyle,
    AuroraStyle? followEndStyle,
    AuroraStyle? workMarkStyle,
    AuroraStyle? codeBlockStyle,
    AuroraStyle? soundBarsStyle,
    AuroraStyle? confirmStyle,
    AuroraStyle? mentionsStyle,
    AuroraStyle? imageViewerStyle,
    AuroraStyle? boardStyle,
  }) => AuroraThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : auroraRecolored(this.textTheme, this.colors, colors)),
    lights: lights ?? this.lights,
    effects: effects ?? this.effects,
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

  /// Between [a] and [b] at [t]. The icons change at the middle.
  static AuroraThemeData lerp(AuroraThemeData a, AuroraThemeData b, double t) {
    if (identical(a, b)) return a;
    AuroraStyle? s(AuroraStyle? x, AuroraStyle? y) => RawStyle.lerp(x, y, t);
    return AuroraThemeData(
      colors: AuroraColors.lerp(a.colors, b.colors, t),
      textTheme: AuroraTextTheme.lerp(a.textTheme, b.textTheme, t),
      lights: AuroraLights.lerp(a.lights, b.lights, t),
      effects: AuroraEffects.lerp(a.effects, b.effects, t),
      device: t < 0.5 ? a.device : b.device,
      glyphs: t < 0.5 ? a.glyphs : b.glyphs,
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
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    lights,
    effects,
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
      other is AuroraThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraColors>('colors', colors))
      ..add(DiagnosticsProperty<AuroraLights>('lights', lights))
      ..add(DiagnosticsProperty<AuroraEffects>('effects', effects))
      ..add(EnumProperty<AuroraDevice>('device', device, defaultValue: null));
  }
}

/// Sets the theme of Northern Lights for [child].
///
/// {@category Theme}
class AuroraTheme extends StatelessWidget {
  /// The theme [data] for [child].
  const AuroraTheme({super.key, required this.data, required this.child});

  /// The theme.
  final AuroraThemeData data;

  /// What has this theme.
  final Widget child;

  /// The smallest size that can be pressed: 44 by 44 for a finger, 24 by 24 for
  /// a mouse. What is drawn smaller can be pressed around it too. For another
  /// size, put a `RawTapTargetScope` above the [AuroraTheme]:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: AuroraApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final AuroraThemeData _fallback = AuroraThemeData.dark();

  /// The nearest theme, or the dark one if there is none.
  static AuroraThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The nearest theme, or null.
  static AuroraThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AuroraScope>()?.data;

  /// The icon that the theme of [context] has for [glyph].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? auroraStrong(this.data)
        : this.data;
    final colors = data.colors;
    final themed = _AuroraScope(
      theme: this,
      data: data,
      child: IconTheme(
        data: IconThemeData(
          color: colors.ink,
          size: 18,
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
      targets: this.data.device == AuroraDevice.mobile
          ? targets.copyWith(pointer: targets.touch)
          : targets,
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<AuroraThemeData>('data', data));
  }
}

class _AuroraScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _AuroraScope({
    required this.theme,
    required this.data,
    required super.child,
  });

  final AuroraTheme theme;

  // The theme's own, or its stronger form.
  final AuroraThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AuroraTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_AuroraScope old) => data != old.data;
}
