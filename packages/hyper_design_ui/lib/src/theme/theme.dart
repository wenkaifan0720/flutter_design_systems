import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/board.dart';
import '../parts/button.dart';
import '../parts/card.dart';
import '../parts/chip.dart';
import '../parts/choices.dart';
import '../parts/confirm.dart';
import '../parts/dialog.dart';
import '../parts/image_viewer.dart';
import '../parts/kit.dart';
import '../parts/list_tile.dart';
import '../parts/mentions.dart';
import '../parts/navigation.dart';
import '../parts/progress.dart';
import '../parts/segmented.dart';
import '../parts/select.dart';
import '../parts/slider.dart';
import '../parts/tabs.dart';
import '../parts/text_field.dart';
import 'colors.dart';
import 'feel.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// Where the navigation bar of a phone is.
///
/// {@category Theme}
enum HyperBarPlace {
  /// Above the page, with space around it.
  floating,

  /// At the bottom of the page, from side to side.
  fixed,
}

/// The device that the components are made for. It sets their [density] and the
/// least size that can be pressed, and nothing else.
///
/// ## Example
///
/// Each device shows its own:
///
/// ```dart
/// class FilmsApp extends StatelessWidget {
///   const FilmsApp({super.key});
///
///   @override
///   Widget build(BuildContext context) => HyperApp(
///     device: HyperDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum HyperDevice {
  /// A computer: fields 46 high, buttons 42, rows 48.
  desktop(RawDensity.compact),

  /// A phone or a tablet: fields 54 high, buttons 50, rows 56. On a computer that is
  /// used with a finger, such as a till, a mouse gets the same room.
  mobile(RawDensity.standard);

  const HyperDevice(this.density);

  /// How high the components are.
  final RawDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static HyperDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}

/// The theme of HyperOS: its colours, its text styles, its [feel], its density,
/// and a style for each kind of component.
///
/// ```dart
/// HyperApp(
///   theme: HyperThemeData.light(
///     // Green in the whole app, and square corners on its cards.
///     feel: const HyperFeel(accent: Color(0xFF1E9E54)),
///     cardStyle: const HyperFeel(corners: 0).asStyle(),
///   ),
///   darkTheme: HyperThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class HyperThemeData with Diagnosticable {
  /// A theme with all values.
  HyperThemeData({
    required this.colors,
    required this.textTheme,
    this.feel = HyperFeel.standard,
    this._density,
    this.device,
    this.bar = HyperBarPlace.floating,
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
  }) : glyphs = glyphs ?? hyperGlyphs;

  /// The dark theme. [feel] has the accent colour and the corners, [bar] says
  /// where the navigation bar of a phone is, and [typeface] is a font of your
  /// own in place of Reddit Sans.
  factory HyperThemeData.dark({
    HyperFeel feel = HyperFeel.standard,
    RawDensity? density,
    HyperDevice? device,
    HyperBarPlace bar = HyperBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    HyperStyle? buttonStyle,
    HyperStyle? iconButtonStyle,
    HyperStyle? textFieldStyle,
    HyperStyle? checkboxStyle,
    HyperStyle? radioStyle,
    HyperStyle? switchStyle,
    HyperStyle? sliderStyle,
    HyperStyle? selectStyle,
    HyperStyle? menuStyle,
    HyperStyle? tabStyle,
    HyperStyle? segmentedStyle,
    HyperStyle? chipStyle,
    HyperStyle? cardStyle,
    HyperStyle? listTileStyle,
    HyperStyle? dialogStyle,
    HyperStyle? toastStyle,
    HyperStyle? progressStyle,
    HyperStyle? navigationStyle,
    HyperStyle? avatarStyle,
    HyperStyle? floatingActionButtonStyle,
    HyperStyle? linkStyle,
    HyperStyle? toggleGroupStyle,
    HyperStyle? toolbarStyle,
    HyperStyle? appBarStyle,
    HyperStyle? paginationStyle,
    HyperStyle? pageDotsStyle,
    HyperStyle? stepProgressStyle,
    HyperStyle? tooltipStyle,
    HyperStyle? popoverStyle,
    HyperStyle? sheetStyle,
    HyperStyle? bannerStyle,
    HyperStyle? commandPaletteStyle,
    HyperStyle? calendarStyle,
    HyperStyle? pickerStyle,
    HyperStyle? ratingStyle,
    HyperStyle? fileUploadStyle,
    HyperStyle? disclosureStyle,
    HyperStyle? listGroupStyle,
    HyperStyle? sectionHeaderStyle,
    HyperStyle? badgeStyle,
    HyperStyle? tagStyle,
    HyperStyle? mediaStyle,
    HyperStyle? descriptionListStyle,
    HyperStyle? timelineStyle,
    HyperStyle? tableStyle,
    HyperStyle? dataTableStyle,
    HyperStyle? treeStyle,
    HyperStyle? reorderableListStyle,
    HyperStyle? swipeActionsStyle,
    HyperStyle? refreshIndicatorStyle,
    HyperStyle? scrollAreaStyle,
    HyperStyle? splitViewStyle,
    HyperStyle? carouselStyle,
    HyperStyle? chatBubbleStyle,
    HyperStyle? statusViewStyle,
    HyperStyle? skeletonStyle,
    HyperStyle? meterStyle,
    HyperStyle? chartStyle,
    HyperStyle? statStyle,
    HyperStyle? swapStyle,
    HyperStyle? animatedRowsStyle,
    HyperStyle? counterStyle,
    HyperStyle? arrivingTextStyle,
    HyperStyle? followEndStyle,
    HyperStyle? workMarkStyle,
    HyperStyle? codeBlockStyle,
    HyperStyle? soundBarsStyle,
    HyperStyle? confirmStyle,
    HyperStyle? mentionsStyle,
    HyperStyle? imageViewerStyle,
    HyperStyle? boardStyle,
  }) => HyperThemeData(
    colors: HyperColors.dark,
    textTheme: HyperTextTheme.from(HyperColors.dark, typeface: typeface),
    feel: feel,
    density: density,
    device: device,
    bar: bar,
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

  /// The light theme, with the same values as [HyperThemeData.dark].
  factory HyperThemeData.light({
    HyperFeel feel = HyperFeel.standard,
    RawDensity? density,
    HyperDevice? device,
    HyperBarPlace bar = HyperBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    HyperStyle? buttonStyle,
    HyperStyle? iconButtonStyle,
    HyperStyle? textFieldStyle,
    HyperStyle? checkboxStyle,
    HyperStyle? radioStyle,
    HyperStyle? switchStyle,
    HyperStyle? sliderStyle,
    HyperStyle? selectStyle,
    HyperStyle? menuStyle,
    HyperStyle? tabStyle,
    HyperStyle? segmentedStyle,
    HyperStyle? chipStyle,
    HyperStyle? cardStyle,
    HyperStyle? listTileStyle,
    HyperStyle? dialogStyle,
    HyperStyle? toastStyle,
    HyperStyle? progressStyle,
    HyperStyle? navigationStyle,
    HyperStyle? avatarStyle,
    HyperStyle? floatingActionButtonStyle,
    HyperStyle? linkStyle,
    HyperStyle? toggleGroupStyle,
    HyperStyle? toolbarStyle,
    HyperStyle? appBarStyle,
    HyperStyle? paginationStyle,
    HyperStyle? pageDotsStyle,
    HyperStyle? stepProgressStyle,
    HyperStyle? tooltipStyle,
    HyperStyle? popoverStyle,
    HyperStyle? sheetStyle,
    HyperStyle? bannerStyle,
    HyperStyle? commandPaletteStyle,
    HyperStyle? calendarStyle,
    HyperStyle? pickerStyle,
    HyperStyle? ratingStyle,
    HyperStyle? fileUploadStyle,
    HyperStyle? disclosureStyle,
    HyperStyle? listGroupStyle,
    HyperStyle? sectionHeaderStyle,
    HyperStyle? badgeStyle,
    HyperStyle? tagStyle,
    HyperStyle? mediaStyle,
    HyperStyle? descriptionListStyle,
    HyperStyle? timelineStyle,
    HyperStyle? tableStyle,
    HyperStyle? dataTableStyle,
    HyperStyle? treeStyle,
    HyperStyle? reorderableListStyle,
    HyperStyle? swipeActionsStyle,
    HyperStyle? refreshIndicatorStyle,
    HyperStyle? scrollAreaStyle,
    HyperStyle? splitViewStyle,
    HyperStyle? carouselStyle,
    HyperStyle? chatBubbleStyle,
    HyperStyle? statusViewStyle,
    HyperStyle? skeletonStyle,
    HyperStyle? meterStyle,
    HyperStyle? chartStyle,
    HyperStyle? statStyle,
    HyperStyle? swapStyle,
    HyperStyle? animatedRowsStyle,
    HyperStyle? counterStyle,
    HyperStyle? arrivingTextStyle,
    HyperStyle? followEndStyle,
    HyperStyle? workMarkStyle,
    HyperStyle? codeBlockStyle,
    HyperStyle? soundBarsStyle,
    HyperStyle? confirmStyle,
    HyperStyle? mentionsStyle,
    HyperStyle? imageViewerStyle,
    HyperStyle? boardStyle,
  }) => HyperThemeData(
    colors: HyperColors.light,
    textTheme: HyperTextTheme.from(HyperColors.light, typeface: typeface),
    feel: feel,
    density: density,
    device: device,
    bar: bar,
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
  final HyperColors colors;

  /// The text styles.
  final HyperTextTheme textTheme;

  /// The corners, the shadows, the glass and what a press does; a value that is
  /// null is that of [HyperFeel.standard].
  final HyperFeel feel;

  /// The height of the components. One that the app set counts whatever the
  /// [device] is. Otherwise it is that of the [device], or
  /// [RawDensity.standard] without one.
  RawDensity get density => _density ?? device?.density ?? RawDensity.standard;
  final RawDensity? _density;

  /// The device that the components are made for: [HyperDevice.desktop] or
  /// [HyperDevice.mobile]. When null, they have the sizes of a phone on a computer
  /// too.
  final HyperDevice? device;

  /// Where the navigation bar of a phone is.
  final HyperBarPlace bar;

  /// The icons that ui_core's widgets show.
  final RawGlyphs glyphs;

  /// The default style of every [HyperButton].
  final HyperStyle? buttonStyle;

  /// The default style of every [HyperIconButton].
  final HyperStyle? iconButtonStyle;

  /// The default style of every [HyperTextField].
  final HyperStyle? textFieldStyle;

  /// The default style of every [HyperCheckbox].
  final HyperStyle? checkboxStyle;

  /// The default style of every [HyperRadio].
  final HyperStyle? radioStyle;

  /// The default style of every [HyperSwitch].
  final HyperStyle? switchStyle;

  /// The default style of every [HyperSlider].
  final HyperStyle? sliderStyle;

  /// The default style of the field of every [HyperSelect].
  final HyperStyle? selectStyle;

  /// The default style of every menu, of [HyperMenu] and [HyperSelect].
  final HyperStyle? menuStyle;

  /// The default style of every [HyperTabBar].
  final HyperStyle? tabStyle;

  /// The default style of every [HyperSegmentedButton].
  final HyperStyle? segmentedStyle;

  /// The default style of every [HyperChip].
  final HyperStyle? chipStyle;

  /// The default style of every [HyperCard].
  final HyperStyle? cardStyle;

  /// The default style of every [HyperListTile].
  final HyperStyle? listTileStyle;

  /// The default style of every [HyperDialog].
  final HyperStyle? dialogStyle;

  /// The default style of every toast.
  final HyperStyle? toastStyle;

  /// The default style of [HyperProgressBar] and [HyperSpinner].
  final HyperStyle? progressStyle;

  /// The default style of the navigation of every [HyperScaffold].
  final HyperStyle? navigationStyle;

  /// The default style of every [HyperAvatar].
  final HyperStyle? avatarStyle;

  /// The default style of every [HyperSwap]. Uses only [RawStyle.motion].
  final HyperStyle? swapStyle;

  /// The default style of every [HyperAnimatedRows]. Uses only
  /// [RawStyle.motion].
  final HyperStyle? animatedRowsStyle;

  /// The default style of every [HyperCounter]. Uses only [RawStyle.motion].
  final HyperStyle? counterStyle;

  /// The default style of every [HyperArrivingText].
  final HyperStyle? arrivingTextStyle;

  /// The default style of the button of every [HyperFollowEnd].
  final HyperStyle? followEndStyle;

  /// The default style of every [HyperWorkMark].
  final HyperStyle? workMarkStyle;

  /// The default style of every [HyperCodeBlock].
  final HyperStyle? codeBlockStyle;

  /// The default style of every [HyperSoundBars].
  final HyperStyle? soundBarsStyle;

  /// The default style of [HyperSlideToConfirm] and [HyperHoldToConfirm].
  final HyperStyle? confirmStyle;

  /// The default style of every [HyperMentions], over [menuStyle].
  final HyperStyle? mentionsStyle;

  /// The default style of the buttons in the image viewer
  /// ([showHyperImageViewer]).
  final HyperStyle? imageViewerStyle;

  /// The default style of the cards of every [HyperBoard].
  final HyperStyle? boardStyle;

  /// The default style of [HyperDisclosure] and [HyperAccordion].
  final HyperStyle? disclosureStyle;

  /// The default style of every [HyperListGroup].
  final HyperStyle? listGroupStyle;

  /// The default style of every [HyperSectionHeader].
  final HyperStyle? sectionHeaderStyle;

  /// The default style of every [HyperBadge].
  final HyperStyle? badgeStyle;

  /// The default style of every [HyperTag].
  final HyperStyle? tagStyle;

  /// The default style of every [HyperMedia].
  final HyperStyle? mediaStyle;

  /// The default style of every [HyperDescriptionList].
  final HyperStyle? descriptionListStyle;

  /// The default style of every [HyperTimeline].
  final HyperStyle? timelineStyle;

  /// The default style of every [HyperTable].
  final HyperStyle? tableStyle;

  /// The default style of every [HyperDataTable].
  final HyperStyle? dataTableStyle;

  /// The default style of every [HyperTree].
  final HyperStyle? treeStyle;

  /// The default style of every [HyperReorderableList].
  final HyperStyle? reorderableListStyle;

  /// The default style of every [HyperSwipeActions].
  final HyperStyle? swipeActionsStyle;

  /// The default style of every [HyperRefreshIndicator].
  final HyperStyle? refreshIndicatorStyle;

  /// The default style of every [HyperScrollArea].
  final HyperStyle? scrollAreaStyle;

  /// The default style of every [HyperSplitView].
  final HyperStyle? splitViewStyle;

  /// The default style of every [HyperCarousel].
  final HyperStyle? carouselStyle;

  /// The default style of every [HyperChatBubble].
  final HyperStyle? chatBubbleStyle;

  /// The default style of every [HyperStatusView].
  final HyperStyle? statusViewStyle;

  /// The default style of every [HyperSkeleton].
  final HyperStyle? skeletonStyle;

  /// The default style of every [HyperMeter].
  final HyperStyle? meterStyle;

  /// The default style of every chart, and of [HyperGauge], [HyperHeatmap] and
  /// [HyperSparkline].
  final HyperStyle? chartStyle;

  /// The default style of every [HyperStat].
  final HyperStyle? statStyle;

  /// The default style of every [HyperFloatingActionButton].
  final HyperStyle? floatingActionButtonStyle;

  /// The default style of [HyperLink] and [HyperBreadcrumb].
  final HyperStyle? linkStyle;

  /// The default style of every [HyperToggleGroup].
  final HyperStyle? toggleGroupStyle;

  /// The default style of every [HyperToolbar].
  final HyperStyle? toolbarStyle;

  /// The default style of every [HyperAppBar].
  final HyperStyle? appBarStyle;

  /// The default style of every [HyperPagination].
  final HyperStyle? paginationStyle;

  /// The default style of every [HyperPageDots].
  final HyperStyle? pageDotsStyle;

  /// The default style of every [HyperStepProgress].
  final HyperStyle? stepProgressStyle;

  /// The default style of every [HyperTooltip].
  final HyperStyle? tooltipStyle;

  /// The default style of [HyperPopover], [HyperHoverCard] and [HyperTour].
  final HyperStyle? popoverStyle;

  /// The default style of [HyperSheet], [HyperSideSheet] and
  /// [HyperActionSheet].
  final HyperStyle? sheetStyle;

  /// The default style of every [HyperBanner].
  final HyperStyle? bannerStyle;

  /// The default style of every [HyperCommandPalette].
  final HyperStyle? commandPaletteStyle;

  /// The default style of every [HyperCalendar].
  final HyperStyle? calendarStyle;

  /// The default style of [HyperRulerPicker], [HyperDialPicker] and
  /// [HyperWheelPicker].
  final HyperStyle? pickerStyle;

  /// The default style of every [HyperRating].
  final HyperStyle? ratingStyle;

  /// The default style of every [HyperFileUpload].
  final HyperStyle? fileUploadStyle;

  /// Whether it is a dark theme.
  bool get isDark => colors.isDark;

  /// A copy with the given values replaced. New [colors] without a [textTheme]
  /// change only the colours of the text.
  HyperThemeData copyWith({
    HyperColors? colors,
    HyperTextTheme? textTheme,
    HyperFeel? feel,
    RawDensity? density,
    HyperDevice? device,
    HyperBarPlace? bar,
    RawGlyphs? glyphs,
    HyperStyle? buttonStyle,
    HyperStyle? iconButtonStyle,
    HyperStyle? textFieldStyle,
    HyperStyle? checkboxStyle,
    HyperStyle? radioStyle,
    HyperStyle? switchStyle,
    HyperStyle? sliderStyle,
    HyperStyle? selectStyle,
    HyperStyle? menuStyle,
    HyperStyle? tabStyle,
    HyperStyle? segmentedStyle,
    HyperStyle? chipStyle,
    HyperStyle? cardStyle,
    HyperStyle? listTileStyle,
    HyperStyle? dialogStyle,
    HyperStyle? toastStyle,
    HyperStyle? progressStyle,
    HyperStyle? navigationStyle,
    HyperStyle? avatarStyle,
    HyperStyle? floatingActionButtonStyle,
    HyperStyle? linkStyle,
    HyperStyle? toggleGroupStyle,
    HyperStyle? toolbarStyle,
    HyperStyle? appBarStyle,
    HyperStyle? paginationStyle,
    HyperStyle? pageDotsStyle,
    HyperStyle? stepProgressStyle,
    HyperStyle? tooltipStyle,
    HyperStyle? popoverStyle,
    HyperStyle? sheetStyle,
    HyperStyle? bannerStyle,
    HyperStyle? commandPaletteStyle,
    HyperStyle? calendarStyle,
    HyperStyle? pickerStyle,
    HyperStyle? ratingStyle,
    HyperStyle? fileUploadStyle,
    HyperStyle? disclosureStyle,
    HyperStyle? listGroupStyle,
    HyperStyle? sectionHeaderStyle,
    HyperStyle? badgeStyle,
    HyperStyle? tagStyle,
    HyperStyle? mediaStyle,
    HyperStyle? descriptionListStyle,
    HyperStyle? timelineStyle,
    HyperStyle? tableStyle,
    HyperStyle? dataTableStyle,
    HyperStyle? treeStyle,
    HyperStyle? reorderableListStyle,
    HyperStyle? swipeActionsStyle,
    HyperStyle? refreshIndicatorStyle,
    HyperStyle? scrollAreaStyle,
    HyperStyle? splitViewStyle,
    HyperStyle? carouselStyle,
    HyperStyle? chatBubbleStyle,
    HyperStyle? statusViewStyle,
    HyperStyle? skeletonStyle,
    HyperStyle? meterStyle,
    HyperStyle? chartStyle,
    HyperStyle? statStyle,
    HyperStyle? swapStyle,
    HyperStyle? animatedRowsStyle,
    HyperStyle? counterStyle,
    HyperStyle? arrivingTextStyle,
    HyperStyle? followEndStyle,
    HyperStyle? workMarkStyle,
    HyperStyle? codeBlockStyle,
    HyperStyle? soundBarsStyle,
    HyperStyle? confirmStyle,
    HyperStyle? mentionsStyle,
    HyperStyle? imageViewerStyle,
    HyperStyle? boardStyle,
  }) => HyperThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : hyperRecolored(this.textTheme, this.colors, colors)),
    feel: feel ?? this.feel,
    density: density ?? _density,
    device: device ?? this.device,
    bar: bar ?? this.bar,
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

  /// This theme for a page with a picture or a colour behind it, as
  /// `HyperScene` sets it: with the colours of [HyperColors.scene] for [shade].
  /// Without a [shade] only dialogs, menus and bars change, to glass
  /// ([HyperColors.onPicture]).
  HyperThemeData onScene(Color? shade) => copyWith(
    colors: shade == null ? colors.onPicture : HyperColors.scene(shade),
  );

  /// Between [a] and [b] at [t].
  static HyperThemeData lerp(HyperThemeData a, HyperThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    HyperStyle? s(HyperStyle? x, HyperStyle? y) => RawStyle.lerp(x, y, t);
    return HyperThemeData(
      colors: HyperColors.lerp(a.colors, b.colors, t),
      textTheme: HyperTextTheme.lerp(a.textTheme, b.textTheme, t),
      feel: HyperFeel.lerp(a.feel, b.feel, t),
      density: a._density == null && b._density == null
          ? null
          : RawDensity.lerp(a.density, b.density, t),
      device: near.device,
      bar: near.bar,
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
    feel,
    _density,
    device,
    bar,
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
      other is HyperThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HyperColors>('colors', colors))
      ..add(DiagnosticsProperty<HyperFeel>('feel', feel))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(EnumProperty<HyperDevice>('device', device, defaultValue: null))
      ..add(EnumProperty<HyperBarPlace>('bar', bar));
  }
}

/// Sets the theme of HyperOS for [child].
///
/// {@category Theme}
class HyperTheme extends StatelessWidget {
  /// The theme [data] for [child].
  const HyperTheme({super.key, required this.data, required this.child});

  /// The theme.
  final HyperThemeData data;

  /// What has this theme.
  final Widget child;

  /// The smallest size that can be pressed: 44 by 44 for a finger, 24 by 24 for
  /// a mouse. What is drawn smaller can be pressed around it too. For another
  /// size, put a `RawTapTargetScope` above the [HyperTheme]:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: HyperApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final HyperThemeData _fallback = HyperThemeData.light();

  /// The nearest theme, or the light one if there is none.
  static HyperThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The nearest theme, or null.
  static HyperThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HyperScope>()?.data;

  /// The icon that the theme of [context] has for [glyph].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? hyperStrong(this.data)
        : this.data;
    final colors = data.colors;
    final accent = data.feel.accent ?? colors.accent;
    final themed = _HyperScope(
      theme: this,
      data: data,
      child: IconTheme(
        data: IconThemeData(
          color: colors.ink,
          size: 22,
          applyTextScaling: true,
        ),
        child: DefaultSelectionStyle(
          cursorColor: accent,
          selectionColor: accent.withValues(alpha: 0.26),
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
      targets: this.data.device == HyperDevice.mobile
          ? targets.copyWith(pointer: targets.touch)
          : targets,
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HyperThemeData>('data', data));
  }
}

class _HyperScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _HyperScope({
    required this.theme,
    required this.data,
    required super.child,
  });

  final HyperTheme theme;

  // The theme's own, or its stronger form.
  final HyperThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      HyperTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_HyperScope old) => data != old.data;
}
