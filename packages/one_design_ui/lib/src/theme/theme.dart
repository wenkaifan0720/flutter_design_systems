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
import 'feel.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// Where the navigation bar of a phone is.
///
/// {@category Theme}
enum OneBarPlace {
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
///   Widget build(BuildContext context) => OneApp(
///     device: OneDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum OneDevice {
  /// A computer: buttons 32 high, rows of a list 44, rows of a menu 40.
  desktop(RawDensity.compact),

  /// A phone or a tablet: buttons 40 high, rows of a list 52, rows of a menu 48.
  /// On a computer that is used with a finger, such as a till, a mouse gets the
  /// same room.
  mobile(RawDensity.standard);

  const OneDevice(this.density);

  /// How high the components are.
  final RawDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static OneDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}

/// The theme of One UI: its colours, its text styles, its [feel], its density, and a style for each kind of component.
///
/// ```dart
/// OneApp(
///   theme: OneThemeData.light(
///     // Green in the whole app, and no empty part over its pages.
///     feel: const OneFeel(accent: Color(0xFF1E9E54), headroom: 0),
///     // No lines between the rows of its groups.
///     listGroupStyle: const OneFeel(lines: false).asStyle(),
///   ),
///   darkTheme: OneThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class OneThemeData with Diagnosticable {
  /// A theme with all values.
  OneThemeData({
    required this.colors,
    required this.textTheme,
    this.feel = OneFeel.standard,
    this._density,
    this.device,
    this.bar = OneBarPlace.floating,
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
  }) : glyphs = glyphs ?? oneGlyphs;

  /// The dark theme. [feel] has the accent colour and the corners, [bar] says where the navigation bar of a phone is,
  /// and [typeface] is a font of your own in place of Figtree.
  factory OneThemeData.dark({
    OneColors colors = OneColors.dark,
    OneFeel feel = OneFeel.standard,
    RawDensity? density,
    OneDevice? device,
    OneBarPlace bar = OneBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    OneStyle? buttonStyle,
    OneStyle? iconButtonStyle,
    OneStyle? textFieldStyle,
    OneStyle? checkboxStyle,
    OneStyle? radioStyle,
    OneStyle? switchStyle,
    OneStyle? sliderStyle,
    OneStyle? selectStyle,
    OneStyle? menuStyle,
    OneStyle? tabStyle,
    OneStyle? segmentedStyle,
    OneStyle? chipStyle,
    OneStyle? cardStyle,
    OneStyle? listTileStyle,
    OneStyle? dialogStyle,
    OneStyle? toastStyle,
    OneStyle? progressStyle,
    OneStyle? navigationStyle,
    OneStyle? avatarStyle,
    OneStyle? floatingActionButtonStyle,
    OneStyle? linkStyle,
    OneStyle? toggleGroupStyle,
    OneStyle? toolbarStyle,
    OneStyle? appBarStyle,
    OneStyle? paginationStyle,
    OneStyle? pageDotsStyle,
    OneStyle? stepProgressStyle,
    OneStyle? tooltipStyle,
    OneStyle? popoverStyle,
    OneStyle? sheetStyle,
    OneStyle? bannerStyle,
    OneStyle? commandPaletteStyle,
    OneStyle? calendarStyle,
    OneStyle? pickerStyle,
    OneStyle? ratingStyle,
    OneStyle? fileUploadStyle,
    OneStyle? disclosureStyle,
    OneStyle? listGroupStyle,
    OneStyle? sectionHeaderStyle,
    OneStyle? badgeStyle,
    OneStyle? tagStyle,
    OneStyle? mediaStyle,
    OneStyle? descriptionListStyle,
    OneStyle? timelineStyle,
    OneStyle? tableStyle,
    OneStyle? dataTableStyle,
    OneStyle? treeStyle,
    OneStyle? reorderableListStyle,
    OneStyle? swipeActionsStyle,
    OneStyle? refreshIndicatorStyle,
    OneStyle? scrollAreaStyle,
    OneStyle? splitViewStyle,
    OneStyle? carouselStyle,
    OneStyle? chatBubbleStyle,
    OneStyle? statusViewStyle,
    OneStyle? skeletonStyle,
    OneStyle? meterStyle,
    OneStyle? chartStyle,
    OneStyle? statStyle,
    OneStyle? swapStyle,
    OneStyle? animatedRowsStyle,
    OneStyle? counterStyle,
    OneStyle? arrivingTextStyle,
    OneStyle? followEndStyle,
    OneStyle? workMarkStyle,
    OneStyle? codeBlockStyle,
    OneStyle? soundBarsStyle,
    OneStyle? confirmStyle,
    OneStyle? mentionsStyle,
    OneStyle? imageViewerStyle,
    OneStyle? boardStyle,
  }) => OneThemeData(
    colors: colors,
    textTheme: OneTextTheme.from(colors, typeface: typeface),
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

  /// The light theme, with the same values as [OneThemeData.dark].
  factory OneThemeData.light({
    OneColors colors = OneColors.light,
    OneFeel feel = OneFeel.standard,
    RawDensity? density,
    OneDevice? device,
    OneBarPlace bar = OneBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    OneStyle? buttonStyle,
    OneStyle? iconButtonStyle,
    OneStyle? textFieldStyle,
    OneStyle? checkboxStyle,
    OneStyle? radioStyle,
    OneStyle? switchStyle,
    OneStyle? sliderStyle,
    OneStyle? selectStyle,
    OneStyle? menuStyle,
    OneStyle? tabStyle,
    OneStyle? segmentedStyle,
    OneStyle? chipStyle,
    OneStyle? cardStyle,
    OneStyle? listTileStyle,
    OneStyle? dialogStyle,
    OneStyle? toastStyle,
    OneStyle? progressStyle,
    OneStyle? navigationStyle,
    OneStyle? avatarStyle,
    OneStyle? floatingActionButtonStyle,
    OneStyle? linkStyle,
    OneStyle? toggleGroupStyle,
    OneStyle? toolbarStyle,
    OneStyle? appBarStyle,
    OneStyle? paginationStyle,
    OneStyle? pageDotsStyle,
    OneStyle? stepProgressStyle,
    OneStyle? tooltipStyle,
    OneStyle? popoverStyle,
    OneStyle? sheetStyle,
    OneStyle? bannerStyle,
    OneStyle? commandPaletteStyle,
    OneStyle? calendarStyle,
    OneStyle? pickerStyle,
    OneStyle? ratingStyle,
    OneStyle? fileUploadStyle,
    OneStyle? disclosureStyle,
    OneStyle? listGroupStyle,
    OneStyle? sectionHeaderStyle,
    OneStyle? badgeStyle,
    OneStyle? tagStyle,
    OneStyle? mediaStyle,
    OneStyle? descriptionListStyle,
    OneStyle? timelineStyle,
    OneStyle? tableStyle,
    OneStyle? dataTableStyle,
    OneStyle? treeStyle,
    OneStyle? reorderableListStyle,
    OneStyle? swipeActionsStyle,
    OneStyle? refreshIndicatorStyle,
    OneStyle? scrollAreaStyle,
    OneStyle? splitViewStyle,
    OneStyle? carouselStyle,
    OneStyle? chatBubbleStyle,
    OneStyle? statusViewStyle,
    OneStyle? skeletonStyle,
    OneStyle? meterStyle,
    OneStyle? chartStyle,
    OneStyle? statStyle,
    OneStyle? swapStyle,
    OneStyle? animatedRowsStyle,
    OneStyle? counterStyle,
    OneStyle? arrivingTextStyle,
    OneStyle? followEndStyle,
    OneStyle? workMarkStyle,
    OneStyle? codeBlockStyle,
    OneStyle? soundBarsStyle,
    OneStyle? confirmStyle,
    OneStyle? mentionsStyle,
    OneStyle? imageViewerStyle,
    OneStyle? boardStyle,
  }) => OneThemeData(
    colors: colors,
    textTheme: OneTextTheme.from(colors, typeface: typeface),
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

  /// The colours.
  final OneColors colors;

  /// The text styles.
  final OneTextTheme textTheme;

  /// The accent colour, the corners and the other values of [OneFeel]; one that is null is that of [OneFeel.standard].
  final OneFeel feel;

  /// The height of the components. One that the app set counts whatever the
  /// [device] is. Otherwise it is that of the [device], or
  /// [RawDensity.standard] without one.
  RawDensity get density => _density ?? device?.density ?? RawDensity.standard;
  final RawDensity? _density;

  /// The device that the components are made for: [OneDevice.desktop] or
  /// [OneDevice.mobile]. When null, they have the sizes of a phone on a computer
  /// too.
  final OneDevice? device;

  /// Where the navigation bar of a phone is.
  final OneBarPlace bar;

  /// The icons that ui_core's widgets show.
  final RawGlyphs glyphs;

  /// The default style of every [OneButton].
  final OneStyle? buttonStyle;

  /// The default style of every [OneIconButton].
  final OneStyle? iconButtonStyle;

  /// The default style of every [OneTextField].
  final OneStyle? textFieldStyle;

  /// The default style of every [OneCheckbox].
  final OneStyle? checkboxStyle;

  /// The default style of every [OneRadio].
  final OneStyle? radioStyle;

  /// The default style of every [OneSwitch].
  final OneStyle? switchStyle;

  /// The default style of every [OneSlider].
  final OneStyle? sliderStyle;

  /// The default style of the field of every [OneSelect].
  final OneStyle? selectStyle;

  /// The default style of every menu, of [OneMenu] and [OneSelect].
  final OneStyle? menuStyle;

  /// The default style of every [OneTabBar].
  final OneStyle? tabStyle;

  /// The default style of every [OneSegmentedButton].
  final OneStyle? segmentedStyle;

  /// The default style of every [OneChip].
  final OneStyle? chipStyle;

  /// The default style of every [OneCard].
  final OneStyle? cardStyle;

  /// The default style of every [OneListTile].
  final OneStyle? listTileStyle;

  /// The default style of every [OneDialog].
  final OneStyle? dialogStyle;

  /// The default style of every toast.
  final OneStyle? toastStyle;

  /// The default style of [OneProgressBar] and [OneSpinner].
  final OneStyle? progressStyle;

  /// The default style of the navigation of every [OneScaffold].
  final OneStyle? navigationStyle;

  /// The default style of every [OneAvatar].
  final OneStyle? avatarStyle;

  /// The default style of every [OneSwap]. Uses only [RawStyle.motion].
  final OneStyle? swapStyle;

  /// The default style of every [OneAnimatedRows]. Uses only [RawStyle.motion].
  final OneStyle? animatedRowsStyle;

  /// The default style of every [OneCounter]. Uses only [RawStyle.motion].
  final OneStyle? counterStyle;

  /// The default style of every [OneArrivingText].
  final OneStyle? arrivingTextStyle;

  /// The default style of the button of every [OneFollowEnd].
  final OneStyle? followEndStyle;

  /// The default style of every [OneWorkMark].
  final OneStyle? workMarkStyle;

  /// The default style of every [OneCodeBlock].
  final OneStyle? codeBlockStyle;

  /// The default style of every [OneSoundBars].
  final OneStyle? soundBarsStyle;

  /// The default style of [OneSlideToConfirm] and [OneHoldToConfirm].
  final OneStyle? confirmStyle;

  /// The default style of every [OneMentions], over [menuStyle].
  final OneStyle? mentionsStyle;

  /// The default style of the buttons in the image viewer
  /// ([showOneImageViewer]).
  final OneStyle? imageViewerStyle;

  /// The default style of the cards of every [OneBoard].
  final OneStyle? boardStyle;

  /// The default style of [OneDisclosure] and [OneAccordion].
  final OneStyle? disclosureStyle;

  /// The default style of every [OneListGroup].
  final OneStyle? listGroupStyle;

  /// The default style of every [OneSectionHeader].
  final OneStyle? sectionHeaderStyle;

  /// The default style of every [OneBadge].
  final OneStyle? badgeStyle;

  /// The default style of every [OneTag].
  final OneStyle? tagStyle;

  /// The default style of every [OneMedia].
  final OneStyle? mediaStyle;

  /// The default style of every [OneDescriptionList].
  final OneStyle? descriptionListStyle;

  /// The default style of every [OneTimeline].
  final OneStyle? timelineStyle;

  /// The default style of every [OneTable].
  final OneStyle? tableStyle;

  /// The default style of every [OneDataTable].
  final OneStyle? dataTableStyle;

  /// The default style of every [OneTree].
  final OneStyle? treeStyle;

  /// The default style of every [OneReorderableList].
  final OneStyle? reorderableListStyle;

  /// The default style of every [OneSwipeActions].
  final OneStyle? swipeActionsStyle;

  /// The default style of every [OneRefreshIndicator].
  final OneStyle? refreshIndicatorStyle;

  /// The default style of every [OneScrollArea].
  final OneStyle? scrollAreaStyle;

  /// The default style of every [OneSplitView].
  final OneStyle? splitViewStyle;

  /// The default style of every [OneCarousel].
  final OneStyle? carouselStyle;

  /// The default style of every [OneChatBubble].
  final OneStyle? chatBubbleStyle;

  /// The default style of every [OneStatusView].
  final OneStyle? statusViewStyle;

  /// The default style of every [OneSkeleton].
  final OneStyle? skeletonStyle;

  /// The default style of every [OneMeter].
  final OneStyle? meterStyle;

  /// The default style of every chart, and of [OneGauge], [OneHeatmap] and [OneSparkline].
  final OneStyle? chartStyle;

  /// The default style of every [OneStat].
  final OneStyle? statStyle;

  /// The default style of every [OneFloatingActionButton].
  final OneStyle? floatingActionButtonStyle;

  /// The default style of [OneLink] and [OneBreadcrumb].
  final OneStyle? linkStyle;

  /// The default style of every [OneToggleGroup].
  final OneStyle? toggleGroupStyle;

  /// The default style of every [OneToolbar].
  final OneStyle? toolbarStyle;

  /// The default style of every [OneAppBar].
  final OneStyle? appBarStyle;

  /// The default style of every [OnePagination].
  final OneStyle? paginationStyle;

  /// The default style of every [OnePageDots].
  final OneStyle? pageDotsStyle;

  /// The default style of every [OneStepProgress].
  final OneStyle? stepProgressStyle;

  /// The default style of every [OneTooltip].
  final OneStyle? tooltipStyle;

  /// The default style of [OnePopover], [OneHoverCard] and [OneTour].
  final OneStyle? popoverStyle;

  /// The default style of [OneSheet], [OneSideSheet] and [OneActionSheet].
  final OneStyle? sheetStyle;

  /// The default style of every [OneBanner].
  final OneStyle? bannerStyle;

  /// The default style of every [OneCommandPalette].
  final OneStyle? commandPaletteStyle;

  /// The default style of every [OneCalendar].
  final OneStyle? calendarStyle;

  /// The default style of [OneRulerPicker], [OneDialPicker] and [OneWheelPicker].
  final OneStyle? pickerStyle;

  /// The default style of every [OneRating].
  final OneStyle? ratingStyle;

  /// The default style of every [OneFileUpload].
  final OneStyle? fileUploadStyle;

  /// Whether it is a dark theme.
  bool get isDark => colors.isDark;

  /// A copy with the given values replaced. New [colors] without a [textTheme] change only the colours of the text.
  OneThemeData copyWith({
    OneColors? colors,
    OneTextTheme? textTheme,
    OneFeel? feel,
    RawDensity? density,
    OneDevice? device,
    OneBarPlace? bar,
    RawGlyphs? glyphs,
    OneStyle? buttonStyle,
    OneStyle? iconButtonStyle,
    OneStyle? textFieldStyle,
    OneStyle? checkboxStyle,
    OneStyle? radioStyle,
    OneStyle? switchStyle,
    OneStyle? sliderStyle,
    OneStyle? selectStyle,
    OneStyle? menuStyle,
    OneStyle? tabStyle,
    OneStyle? segmentedStyle,
    OneStyle? chipStyle,
    OneStyle? cardStyle,
    OneStyle? listTileStyle,
    OneStyle? dialogStyle,
    OneStyle? toastStyle,
    OneStyle? progressStyle,
    OneStyle? navigationStyle,
    OneStyle? avatarStyle,
    OneStyle? floatingActionButtonStyle,
    OneStyle? linkStyle,
    OneStyle? toggleGroupStyle,
    OneStyle? toolbarStyle,
    OneStyle? appBarStyle,
    OneStyle? paginationStyle,
    OneStyle? pageDotsStyle,
    OneStyle? stepProgressStyle,
    OneStyle? tooltipStyle,
    OneStyle? popoverStyle,
    OneStyle? sheetStyle,
    OneStyle? bannerStyle,
    OneStyle? commandPaletteStyle,
    OneStyle? calendarStyle,
    OneStyle? pickerStyle,
    OneStyle? ratingStyle,
    OneStyle? fileUploadStyle,
    OneStyle? disclosureStyle,
    OneStyle? listGroupStyle,
    OneStyle? sectionHeaderStyle,
    OneStyle? badgeStyle,
    OneStyle? tagStyle,
    OneStyle? mediaStyle,
    OneStyle? descriptionListStyle,
    OneStyle? timelineStyle,
    OneStyle? tableStyle,
    OneStyle? dataTableStyle,
    OneStyle? treeStyle,
    OneStyle? reorderableListStyle,
    OneStyle? swipeActionsStyle,
    OneStyle? refreshIndicatorStyle,
    OneStyle? scrollAreaStyle,
    OneStyle? splitViewStyle,
    OneStyle? carouselStyle,
    OneStyle? chatBubbleStyle,
    OneStyle? statusViewStyle,
    OneStyle? skeletonStyle,
    OneStyle? meterStyle,
    OneStyle? chartStyle,
    OneStyle? statStyle,
    OneStyle? swapStyle,
    OneStyle? animatedRowsStyle,
    OneStyle? counterStyle,
    OneStyle? arrivingTextStyle,
    OneStyle? followEndStyle,
    OneStyle? workMarkStyle,
    OneStyle? codeBlockStyle,
    OneStyle? soundBarsStyle,
    OneStyle? confirmStyle,
    OneStyle? mentionsStyle,
    OneStyle? imageViewerStyle,
    OneStyle? boardStyle,
  }) => OneThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : oneRecolored(this.textTheme, this.colors, colors)),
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

  /// Between [a] and [b] at [t].
  static OneThemeData lerp(OneThemeData a, OneThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    OneStyle? s(OneStyle? x, OneStyle? y) => RawStyle.lerp(x, y, t);
    return OneThemeData(
      colors: OneColors.lerp(a.colors, b.colors, t),
      textTheme: OneTextTheme.lerp(a.textTheme, b.textTheme, t),
      feel: OneFeel.lerp(a.feel, b.feel, t),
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
      other is OneThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OneColors>('colors', colors))
      ..add(DiagnosticsProperty<OneFeel>('feel', feel))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(EnumProperty<OneDevice>('device', device, defaultValue: null))
      ..add(EnumProperty<OneBarPlace>('bar', bar));
  }
}

/// Sets the theme of One UI for [child].
///
/// {@category Theme}
class OneTheme extends StatelessWidget {
  /// The theme [data] for [child].
  const OneTheme({super.key, required this.data, required this.child});

  /// The theme.
  final OneThemeData data;

  /// What has this theme.
  final Widget child;

  /// The smallest size that can be pressed: 44 by 44 for a finger, 24 by 24 for a mouse. What is drawn smaller can be
  /// pressed around it too. For another size, put a `RawTapTargetScope` above the [OneTheme]:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: OneApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final OneThemeData _fallback = OneThemeData.light();

  /// The nearest theme, or the light one if there is none.
  static OneThemeData of(BuildContext context) => maybeOf(context) ?? _fallback;

  /// The nearest theme, or null.
  static OneThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OneScope>()?.data;

  /// The icon that the theme of [context] has for [glyph].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? oneStrong(this.data)
        : this.data;
    final colors = data.colors;
    final accent = data.feel.accent ?? colors.accent;
    final themed = _OneScope(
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
      targets: this.data.device == OneDevice.mobile
          ? targets.copyWith(pointer: targets.touch)
          : targets,
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<OneThemeData>('data', data));
  }
}

class _OneScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _OneScope({
    required this.theme,
    required this.data,
    required super.child,
  });

  final OneTheme theme;

  // The theme's own, or its stronger form.
  final OneThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      OneTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_OneScope old) => data != old.data;
}
