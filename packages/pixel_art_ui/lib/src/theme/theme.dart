import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/motion.dart';
import '../icons/icons.dart';
import 'colors.dart';
import 'style.dart';
import 'text_theme.dart';

/// Pixel's theme: its [colors], its [textTheme], how much decoration shows
/// ([effects]), its frame rate ([motion]) and the glyphs ui_core's parts
/// draw ([glyphs]).
///
/// The art grid is Pixel's own and not a setting: an art pixel is
/// [PixelGrid.defaultArtPixel] logical pixels.
///
/// ```dart
/// PixelApp(
///   theme: PixelThemeData.day(),
///   darkTheme: PixelThemeData.night(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PixelThemeData with Diagnosticable {
  /// A theme of the given parts; Pixel's own by day where one is null.
  PixelThemeData({
    PixelColors? colors,
    PixelTextTheme? textTheme,
    this.effects = PixelEffects.full,
    this.motion = PixelMotion.standard,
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
    this.chipStyle,
    this.cardStyle,
    this.listTileStyle,
    this.dialogStyle,
    this.toastStyle,
    this.progressStyle,
    this.spinnerStyle,
    this.avatarStyle,
    this.comboboxStyle,
    this.tagInputStyle,
    this.numberFieldStyle,
    this.otpFieldStyle,
    this.fileUploadStyle,
    this.calendarStyle,
    this.datePickerStyle,
    this.timeFieldStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.rulerPickerStyle,
    this.dialPickerStyle,
    this.sheetStyle,
    this.actionSheetStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.tourStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.segmentedStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.kbdStyle,
    this.toolbarStyle,
    this.disclosureStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.dividerStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.carouselStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.refreshIndicatorStyle,
    this.treeStyle,
    this.timelineStyle,
    this.badgeStyle,
    this.mediaStyle,
    this.descriptionListStyle,
    this.bannerStyle,
    this.skeletonStyle,
    this.statusViewStyle,
    this.ratingStyle,
    this.meterStyle,
    this.chartStyle,
    this.statStyle,
    this.chatBubbleStyle,
    this.appBarStyle,
    this.scaffoldStyle,
    this.navigationStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.sectionHeaderStyle,
  }) : colors = colors ?? PixelColors.day(),
       textTheme = textTheme ?? PixelTextTheme.standard(),
       glyphs = glyphs ?? pixelGlyphs,
       _reference = null;

  PixelThemeData._resolved(PixelThemeData reference, this.textTheme)
    : colors = reference.colors,
      effects = reference.effects,
      motion = reference.motion,
      glyphs = reference.glyphs,
      buttonStyle = reference.buttonStyle,
      iconButtonStyle = reference.iconButtonStyle,
      textFieldStyle = reference.textFieldStyle,
      checkboxStyle = reference.checkboxStyle,
      radioStyle = reference.radioStyle,
      switchStyle = reference.switchStyle,
      sliderStyle = reference.sliderStyle,
      selectStyle = reference.selectStyle,
      menuStyle = reference.menuStyle,
      tabStyle = reference.tabStyle,
      chipStyle = reference.chipStyle,
      cardStyle = reference.cardStyle,
      listTileStyle = reference.listTileStyle,
      dialogStyle = reference.dialogStyle,
      toastStyle = reference.toastStyle,
      progressStyle = reference.progressStyle,
      spinnerStyle = reference.spinnerStyle,
      avatarStyle = reference.avatarStyle,
      comboboxStyle = reference.comboboxStyle,
      tagInputStyle = reference.tagInputStyle,
      numberFieldStyle = reference.numberFieldStyle,
      otpFieldStyle = reference.otpFieldStyle,
      fileUploadStyle = reference.fileUploadStyle,
      calendarStyle = reference.calendarStyle,
      datePickerStyle = reference.datePickerStyle,
      timeFieldStyle = reference.timeFieldStyle,
      wheelPickerStyle = reference.wheelPickerStyle,
      colorPickerStyle = reference.colorPickerStyle,
      rulerPickerStyle = reference.rulerPickerStyle,
      dialPickerStyle = reference.dialPickerStyle,
      sheetStyle = reference.sheetStyle,
      actionSheetStyle = reference.actionSheetStyle,
      popoverStyle = reference.popoverStyle,
      tooltipStyle = reference.tooltipStyle,
      tourStyle = reference.tourStyle,
      buttonGroupStyle = reference.buttonGroupStyle,
      toggleGroupStyle = reference.toggleGroupStyle,
      segmentedStyle = reference.segmentedStyle,
      splitButtonStyle = reference.splitButtonStyle,
      linkStyle = reference.linkStyle,
      kbdStyle = reference.kbdStyle,
      toolbarStyle = reference.toolbarStyle,
      disclosureStyle = reference.disclosureStyle,
      tableStyle = reference.tableStyle,
      dataTableStyle = reference.dataTableStyle,
      dividerStyle = reference.dividerStyle,
      scrollAreaStyle = reference.scrollAreaStyle,
      splitViewStyle = reference.splitViewStyle,
      carouselStyle = reference.carouselStyle,
      reorderableListStyle = reference.reorderableListStyle,
      swipeActionsStyle = reference.swipeActionsStyle,
      refreshIndicatorStyle = reference.refreshIndicatorStyle,
      treeStyle = reference.treeStyle,
      timelineStyle = reference.timelineStyle,
      badgeStyle = reference.badgeStyle,
      mediaStyle = reference.mediaStyle,
      descriptionListStyle = reference.descriptionListStyle,
      bannerStyle = reference.bannerStyle,
      skeletonStyle = reference.skeletonStyle,
      statusViewStyle = reference.statusViewStyle,
      ratingStyle = reference.ratingStyle,
      meterStyle = reference.meterStyle,
      chartStyle = reference.chartStyle,
      statStyle = reference.statStyle,
      chatBubbleStyle = reference.chatBubbleStyle,
      appBarStyle = reference.appBarStyle,
      scaffoldStyle = reference.scaffoldStyle,
      navigationStyle = reference.navigationStyle,
      breadcrumbStyle = reference.breadcrumbStyle,
      paginationStyle = reference.paginationStyle,
      stepProgressStyle = reference.stepProgressStyle,
      pageDotsStyle = reference.pageDotsStyle,
      menuBarStyle = reference.menuBarStyle,
      commandPaletteStyle = reference.commandPaletteStyle,
      sectionHeaderStyle = reference.sectionHeaderStyle,
      _reference = reference;

  /// Pixel by day: indigo ink on parchment.
  factory PixelThemeData.day({PixelEffects effects = PixelEffects.full}) =>
      PixelThemeData(colors: PixelColors.day(), effects: effects);

  /// Pixel by night: pale ink on a deep blue night.
  factory PixelThemeData.night({PixelEffects effects = PixelEffects.full}) =>
      PixelThemeData(colors: PixelColors.night(), effects: effects);

  /// A theme from a few colours, as [PixelColors.from] makes them.
  factory PixelThemeData.from({
    required Brightness brightness,
    required Color fill,
    Color? onFill,
    Color? background,
    Color? surface,
    Color? edge,
    Color? text,
    Color? focus,
    PixelEffects effects = PixelEffects.full,
  }) => PixelThemeData(
    colors: PixelColors.from(
      brightness: brightness,
      fill: fill,
      onFill: onFill,
      background: background,
      surface: surface,
      edge: edge,
      text: text,
      focus: focus,
    ),
    effects: effects,
  );

  /// Pixel's palette as a picker shows it.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'twilight',
    label: 'Twilight',
    swatches: [Color(0xFF4660E6), Color(0xFFFBF6E8), Color(0xFF33265A)],
    darkSwatches: [Color(0xFFFFCC3D), Color(0xFF262F78), Color(0xFF0E1030)],
  );

  /// The palette.
  final PixelColors colors;

  /// The type. From [PixelTheme.of] it is made for the view (sized on the
  /// device's pixels and the reader's text size).
  final PixelTextTheme textTheme;

  /// How much decoration shows.
  final PixelEffects effects;

  /// The frame rate.
  final PixelMotion motion;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Styles [PixelButton], under each one's own `style`.
  final PixelStyle? buttonStyle;

  /// Styles [PixelIconButton], under each one's own `style`.
  final PixelStyle? iconButtonStyle;

  /// Styles [PixelTextField] (and the search, password and number fields and
  /// the combobox built on it), under each one's own `style`.
  final PixelStyle? textFieldStyle;

  /// Styles [PixelCheckbox] and a check box group, under each one's own
  /// `style`.
  final PixelStyle? checkboxStyle;

  /// Styles [PixelRadio], under each one's own `style`.
  final PixelStyle? radioStyle;

  /// Styles [PixelSwitch], under each one's own `style`.
  final PixelStyle? switchStyle;

  /// Styles [PixelSlider] and the range slider, under each one's own `style`.
  final PixelStyle? sliderStyle;

  /// Styles [PixelSelect], under each one's own `style`.
  final PixelStyle? selectStyle;

  /// Styles a menu: a select's, a context menu, a menu bar's, the text
  /// selection menu, under each one's own `style`.
  final PixelStyle? menuStyle;

  /// Styles a [PixelTabBar]'s tabs, under each one's own `style`.
  final PixelStyle? tabStyle;

  /// Styles [PixelChip] and a tag, under each one's own `style`.
  final PixelStyle? chipStyle;

  /// Styles [PixelCard], under each one's own `style`.
  final PixelStyle? cardStyle;

  /// Styles [PixelListTile], under each one's own `style`.
  final PixelStyle? listTileStyle;

  /// Styles [PixelDialog], under each one's own `style`.
  final PixelStyle? dialogStyle;

  /// Styles a toast, under each one's own `style`.
  final PixelStyle? toastStyle;

  /// Styles [PixelProgressBar], under each one's own `style`.
  final PixelStyle? progressStyle;

  /// Styles [PixelSpinner], under each one's own `style`.
  final PixelStyle? spinnerStyle;

  /// Styles [PixelAvatar] and an avatar group, under each one's own `style`.
  final PixelStyle? avatarStyle;

  /// Styles a combobox, under each one's own `style`.
  final PixelStyle? comboboxStyle;

  /// Styles a tag input, under each one's own `style`.
  final PixelStyle? tagInputStyle;

  /// Styles a number field, under each one's own `style`.
  final PixelStyle? numberFieldStyle;

  /// Styles a one-time code field, under each one's own `style`.
  final PixelStyle? otpFieldStyle;

  /// Styles a file upload, under each one's own `style`.
  final PixelStyle? fileUploadStyle;

  /// Styles a calendar, under each one's own `style`.
  final PixelStyle? calendarStyle;

  /// Styles a date picker and the date of a date-time picker, under each one's
  /// own `style`.
  final PixelStyle? datePickerStyle;

  /// Styles a time field, under each one's own `style`.
  final PixelStyle? timeFieldStyle;

  /// Styles a wheel picker, under each one's own `style`.
  final PixelStyle? wheelPickerStyle;

  /// Styles a colour picker, under each one's own `style`.
  final PixelStyle? colorPickerStyle;

  /// Styles a ruler picker, under each one's own `style`.
  final PixelStyle? rulerPickerStyle;

  /// Styles a dial picker, under each one's own `style`.
  final PixelStyle? dialPickerStyle;

  /// Styles a bottom or side sheet, under each one's own `style`.
  final PixelStyle? sheetStyle;

  /// Styles an action sheet, under each one's own `style`.
  final PixelStyle? actionSheetStyle;

  /// Styles a popover and a hover card, under each one's own `style`.
  final PixelStyle? popoverStyle;

  /// Styles a tooltip, under each one's own `style`.
  final PixelStyle? tooltipStyle;

  /// Styles a tour's step, under each one's own `style`.
  final PixelStyle? tourStyle;

  /// Styles a button group, under each one's own `style`.
  final PixelStyle? buttonGroupStyle;

  /// Styles a toggle group, under each one's own `style`.
  final PixelStyle? toggleGroupStyle;

  /// Styles a segmented button, under each one's own `style`.
  final PixelStyle? segmentedStyle;

  /// Styles a split button, under each one's own `style`.
  final PixelStyle? splitButtonStyle;

  /// Styles a link, under each one's own `style`.
  final PixelStyle? linkStyle;

  /// Styles a key cap, under each one's own `style`.
  final PixelStyle? kbdStyle;

  /// Styles a toolbar, under each one's own `style`.
  final PixelStyle? toolbarStyle;

  /// Styles a disclosure and an accordion, under each one's own `style`.
  final PixelStyle? disclosureStyle;

  /// Styles a table, under each one's own `style`.
  final PixelStyle? tableStyle;

  /// Styles a data table, under each one's own `style`.
  final PixelStyle? dataTableStyle;

  /// Styles [PixelDivider], under each one's own `style`.
  final PixelStyle? dividerStyle;

  /// Styles a scroll area, under each one's own `style`.
  final PixelStyle? scrollAreaStyle;

  /// Styles a split view, under each one's own `style`.
  final PixelStyle? splitViewStyle;

  /// Styles a carousel, under each one's own `style`.
  final PixelStyle? carouselStyle;

  /// Styles a reorderable list, under each one's own `style`.
  final PixelStyle? reorderableListStyle;

  /// Styles swipe actions, under each one's own `style`.
  final PixelStyle? swipeActionsStyle;

  /// Styles a refresh indicator, under each one's own `style`.
  final PixelStyle? refreshIndicatorStyle;

  /// Styles a tree, under each one's own `style`.
  final PixelStyle? treeStyle;

  /// Styles a timeline, under each one's own `style`.
  final PixelStyle? timelineStyle;

  /// Styles a badge, under each one's own `style`.
  final PixelStyle? badgeStyle;

  /// Styles a media frame, under each one's own `style`.
  final PixelStyle? mediaStyle;

  /// Styles a description list, under each one's own `style`.
  final PixelStyle? descriptionListStyle;

  /// Styles a banner, under each one's own `style`.
  final PixelStyle? bannerStyle;

  /// Styles a skeleton, under each one's own `style`.
  final PixelStyle? skeletonStyle;

  /// Styles a status view, under each one's own `style`.
  final PixelStyle? statusViewStyle;

  /// Styles a rating, under each one's own `style`.
  final PixelStyle? ratingStyle;

  /// Styles a meter and a gauge, under each one's own `style`.
  final PixelStyle? meterStyle;

  /// Styles a chart, under each one's own `style`.
  final PixelStyle? chartStyle;

  /// Styles a stat tile, under each one's own `style`.
  final PixelStyle? statStyle;

  /// Styles a chat bubble, under each one's own `style`.
  final PixelStyle? chatBubbleStyle;

  /// Styles an app bar, under each one's own `style`.
  final PixelStyle? appBarStyle;

  /// Styles a scaffold, under each one's own `style`.
  final PixelStyle? scaffoldStyle;

  /// Styles a navigation bar and rail, under each one's own `style`.
  final PixelStyle? navigationStyle;

  /// Styles a breadcrumb, under each one's own `style`.
  final PixelStyle? breadcrumbStyle;

  /// Styles pagination, under each one's own `style`.
  final PixelStyle? paginationStyle;

  /// Styles step progress, under each one's own `style`.
  final PixelStyle? stepProgressStyle;

  /// Styles page dots, under each one's own `style`.
  final PixelStyle? pageDotsStyle;

  /// Styles a menu bar, under each one's own `style`.
  final PixelStyle? menuBarStyle;

  /// Styles a command palette, under each one's own `style`.
  final PixelStyle? commandPaletteStyle;

  /// Styles a section header, under each one's own `style`.
  final PixelStyle? sectionHeaderStyle;

  final PixelThemeData? _reference;

  /// Whether it is a day or a night theme.
  Brightness get brightness => colors.brightness;

  /// The theme as given, before [PixelTheme.of] made its type for the view.
  PixelThemeData get reference => _reference ?? this;

  /// A copy with the given parts.
  PixelThemeData copyWith({
    PixelColors? colors,
    PixelTextTheme? textTheme,
    PixelEffects? effects,
    PixelMotion? motion,
    RawGlyphs? glyphs,
    PixelStyle? buttonStyle,
    PixelStyle? iconButtonStyle,
    PixelStyle? textFieldStyle,
    PixelStyle? checkboxStyle,
    PixelStyle? radioStyle,
    PixelStyle? switchStyle,
    PixelStyle? sliderStyle,
    PixelStyle? selectStyle,
    PixelStyle? menuStyle,
    PixelStyle? tabStyle,
    PixelStyle? chipStyle,
    PixelStyle? cardStyle,
    PixelStyle? listTileStyle,
    PixelStyle? dialogStyle,
    PixelStyle? toastStyle,
    PixelStyle? progressStyle,
    PixelStyle? spinnerStyle,
    PixelStyle? avatarStyle,
    PixelStyle? comboboxStyle,
    PixelStyle? tagInputStyle,
    PixelStyle? numberFieldStyle,
    PixelStyle? otpFieldStyle,
    PixelStyle? fileUploadStyle,
    PixelStyle? calendarStyle,
    PixelStyle? datePickerStyle,
    PixelStyle? timeFieldStyle,
    PixelStyle? wheelPickerStyle,
    PixelStyle? colorPickerStyle,
    PixelStyle? rulerPickerStyle,
    PixelStyle? dialPickerStyle,
    PixelStyle? sheetStyle,
    PixelStyle? actionSheetStyle,
    PixelStyle? popoverStyle,
    PixelStyle? tooltipStyle,
    PixelStyle? tourStyle,
    PixelStyle? buttonGroupStyle,
    PixelStyle? toggleGroupStyle,
    PixelStyle? segmentedStyle,
    PixelStyle? splitButtonStyle,
    PixelStyle? linkStyle,
    PixelStyle? kbdStyle,
    PixelStyle? toolbarStyle,
    PixelStyle? disclosureStyle,
    PixelStyle? tableStyle,
    PixelStyle? dataTableStyle,
    PixelStyle? dividerStyle,
    PixelStyle? scrollAreaStyle,
    PixelStyle? splitViewStyle,
    PixelStyle? carouselStyle,
    PixelStyle? reorderableListStyle,
    PixelStyle? swipeActionsStyle,
    PixelStyle? refreshIndicatorStyle,
    PixelStyle? treeStyle,
    PixelStyle? timelineStyle,
    PixelStyle? badgeStyle,
    PixelStyle? mediaStyle,
    PixelStyle? descriptionListStyle,
    PixelStyle? bannerStyle,
    PixelStyle? skeletonStyle,
    PixelStyle? statusViewStyle,
    PixelStyle? ratingStyle,
    PixelStyle? meterStyle,
    PixelStyle? chartStyle,
    PixelStyle? statStyle,
    PixelStyle? chatBubbleStyle,
    PixelStyle? appBarStyle,
    PixelStyle? scaffoldStyle,
    PixelStyle? navigationStyle,
    PixelStyle? breadcrumbStyle,
    PixelStyle? paginationStyle,
    PixelStyle? stepProgressStyle,
    PixelStyle? pageDotsStyle,
    PixelStyle? menuBarStyle,
    PixelStyle? commandPaletteStyle,
    PixelStyle? sectionHeaderStyle,
  }) => PixelThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? reference.textTheme,
    effects: effects ?? this.effects,
    motion: motion ?? this.motion,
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
    chipStyle: chipStyle ?? this.chipStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    comboboxStyle: comboboxStyle ?? this.comboboxStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    rulerPickerStyle: rulerPickerStyle ?? this.rulerPickerStyle,
    dialPickerStyle: dialPickerStyle ?? this.dialPickerStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    tourStyle: tourStyle ?? this.tourStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    statStyle: statStyle ?? this.statStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
  );

  /// [a] until half way, then [b]: a theme changes in one step.
  static PixelThemeData lerp(PixelThemeData a, PixelThemeData b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.effects == effects &&
      other.motion == motion &&
      other.glyphs == glyphs &&
      other.buttonStyle == buttonStyle &&
      other.iconButtonStyle == iconButtonStyle &&
      other.textFieldStyle == textFieldStyle &&
      other.checkboxStyle == checkboxStyle &&
      other.radioStyle == radioStyle &&
      other.switchStyle == switchStyle &&
      other.sliderStyle == sliderStyle &&
      other.selectStyle == selectStyle &&
      other.menuStyle == menuStyle &&
      other.tabStyle == tabStyle &&
      other.chipStyle == chipStyle &&
      other.cardStyle == cardStyle &&
      other.listTileStyle == listTileStyle &&
      other.dialogStyle == dialogStyle &&
      other.toastStyle == toastStyle &&
      other.progressStyle == progressStyle &&
      other.spinnerStyle == spinnerStyle &&
      other.avatarStyle == avatarStyle &&
      other.comboboxStyle == comboboxStyle &&
      other.tagInputStyle == tagInputStyle &&
      other.numberFieldStyle == numberFieldStyle &&
      other.otpFieldStyle == otpFieldStyle &&
      other.fileUploadStyle == fileUploadStyle &&
      other.calendarStyle == calendarStyle &&
      other.datePickerStyle == datePickerStyle &&
      other.timeFieldStyle == timeFieldStyle &&
      other.wheelPickerStyle == wheelPickerStyle &&
      other.colorPickerStyle == colorPickerStyle &&
      other.rulerPickerStyle == rulerPickerStyle &&
      other.dialPickerStyle == dialPickerStyle &&
      other.sheetStyle == sheetStyle &&
      other.actionSheetStyle == actionSheetStyle &&
      other.popoverStyle == popoverStyle &&
      other.tooltipStyle == tooltipStyle &&
      other.tourStyle == tourStyle &&
      other.buttonGroupStyle == buttonGroupStyle &&
      other.toggleGroupStyle == toggleGroupStyle &&
      other.segmentedStyle == segmentedStyle &&
      other.splitButtonStyle == splitButtonStyle &&
      other.linkStyle == linkStyle &&
      other.kbdStyle == kbdStyle &&
      other.toolbarStyle == toolbarStyle &&
      other.disclosureStyle == disclosureStyle &&
      other.tableStyle == tableStyle &&
      other.dataTableStyle == dataTableStyle &&
      other.dividerStyle == dividerStyle &&
      other.scrollAreaStyle == scrollAreaStyle &&
      other.splitViewStyle == splitViewStyle &&
      other.carouselStyle == carouselStyle &&
      other.reorderableListStyle == reorderableListStyle &&
      other.swipeActionsStyle == swipeActionsStyle &&
      other.refreshIndicatorStyle == refreshIndicatorStyle &&
      other.treeStyle == treeStyle &&
      other.timelineStyle == timelineStyle &&
      other.badgeStyle == badgeStyle &&
      other.mediaStyle == mediaStyle &&
      other.descriptionListStyle == descriptionListStyle &&
      other.bannerStyle == bannerStyle &&
      other.skeletonStyle == skeletonStyle &&
      other.statusViewStyle == statusViewStyle &&
      other.ratingStyle == ratingStyle &&
      other.meterStyle == meterStyle &&
      other.chartStyle == chartStyle &&
      other.statStyle == statStyle &&
      other.chatBubbleStyle == chatBubbleStyle &&
      other.appBarStyle == appBarStyle &&
      other.scaffoldStyle == scaffoldStyle &&
      other.navigationStyle == navigationStyle &&
      other.breadcrumbStyle == breadcrumbStyle &&
      other.paginationStyle == paginationStyle &&
      other.stepProgressStyle == stepProgressStyle &&
      other.pageDotsStyle == pageDotsStyle &&
      other.menuBarStyle == menuBarStyle &&
      other.commandPaletteStyle == commandPaletteStyle &&
      other.sectionHeaderStyle == sectionHeaderStyle;

  @override
  int get hashCode => Object.hashAll([
    colors,
    textTheme,
    effects,
    motion,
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
    chipStyle,
    cardStyle,
    listTileStyle,
    dialogStyle,
    toastStyle,
    progressStyle,
    spinnerStyle,
    avatarStyle,
    comboboxStyle,
    tagInputStyle,
    numberFieldStyle,
    otpFieldStyle,
    fileUploadStyle,
    calendarStyle,
    datePickerStyle,
    timeFieldStyle,
    wheelPickerStyle,
    colorPickerStyle,
    rulerPickerStyle,
    dialPickerStyle,
    sheetStyle,
    actionSheetStyle,
    popoverStyle,
    tooltipStyle,
    tourStyle,
    buttonGroupStyle,
    toggleGroupStyle,
    segmentedStyle,
    splitButtonStyle,
    linkStyle,
    kbdStyle,
    toolbarStyle,
    disclosureStyle,
    tableStyle,
    dataTableStyle,
    dividerStyle,
    scrollAreaStyle,
    splitViewStyle,
    carouselStyle,
    reorderableListStyle,
    swipeActionsStyle,
    refreshIndicatorStyle,
    treeStyle,
    timelineStyle,
    badgeStyle,
    mediaStyle,
    descriptionListStyle,
    bannerStyle,
    skeletonStyle,
    statusViewStyle,
    ratingStyle,
    meterStyle,
    chartStyle,
    statStyle,
    chatBubbleStyle,
    appBarStyle,
    scaffoldStyle,
    navigationStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    sectionHeaderStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelColors>('colors', colors))
      ..add(EnumProperty<PixelEffects>('effects', effects))
      ..add(DiagnosticsProperty<PixelMotion>('motion', motion))
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'iconButtonStyle',
          iconButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'textFieldStyle',
          textFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'checkboxStyle',
          checkboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'radioStyle',
          radioStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'switchStyle',
          switchStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'sliderStyle',
          sliderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'selectStyle',
          selectStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'menuStyle',
          menuStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tabStyle',
          tabStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'chipStyle',
          chipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'cardStyle',
          cardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'listTileStyle',
          listTileStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dialogStyle',
          dialogStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'toastStyle',
          toastStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'progressStyle',
          progressStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'spinnerStyle',
          spinnerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'avatarStyle',
          avatarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'comboboxStyle',
          comboboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tagInputStyle',
          tagInputStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'numberFieldStyle',
          numberFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'otpFieldStyle',
          otpFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'fileUploadStyle',
          fileUploadStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'calendarStyle',
          calendarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'datePickerStyle',
          datePickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'timeFieldStyle',
          timeFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'wheelPickerStyle',
          wheelPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'colorPickerStyle',
          colorPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'rulerPickerStyle',
          rulerPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dialPickerStyle',
          dialPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'sheetStyle',
          sheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'actionSheetStyle',
          actionSheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'popoverStyle',
          popoverStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tooltipStyle',
          tooltipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tourStyle',
          tourStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'buttonGroupStyle',
          buttonGroupStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'toggleGroupStyle',
          toggleGroupStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'segmentedStyle',
          segmentedStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'splitButtonStyle',
          splitButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'linkStyle',
          linkStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'kbdStyle',
          kbdStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'toolbarStyle',
          toolbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'disclosureStyle',
          disclosureStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tableStyle',
          tableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dataTableStyle',
          dataTableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dividerStyle',
          dividerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'scrollAreaStyle',
          scrollAreaStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'splitViewStyle',
          splitViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'carouselStyle',
          carouselStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'reorderableListStyle',
          reorderableListStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'swipeActionsStyle',
          swipeActionsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'refreshIndicatorStyle',
          refreshIndicatorStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'treeStyle',
          treeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'timelineStyle',
          timelineStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'badgeStyle',
          badgeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'mediaStyle',
          mediaStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'descriptionListStyle',
          descriptionListStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'bannerStyle',
          bannerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'statusViewStyle',
          statusViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'ratingStyle',
          ratingStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'meterStyle',
          meterStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'chartStyle',
          chartStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'statStyle',
          statStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'chatBubbleStyle',
          chatBubbleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'appBarStyle',
          appBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'scaffoldStyle',
          scaffoldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'navigationStyle',
          navigationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'breadcrumbStyle',
          breadcrumbStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'paginationStyle',
          paginationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'stepProgressStyle',
          stepProgressStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'pageDotsStyle',
          pageDotsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'menuBarStyle',
          menuBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'commandPaletteStyle',
          commandPaletteStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'sectionHeaderStyle',
          sectionHeaderStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives a subtree Pixel's theme: its type made for the view's density, the
/// reader's text size and the locale, the art grid, the words' colour, and
/// ui_core's glyphs and selection colours.
///
/// The reader's text size is spent here, on the pixel ladder: below it the
/// text scaler is 1, and the theme's styles are already at their size.
///
/// {@category Theme}
class PixelTheme extends StatelessWidget {
  /// Gives [child] [data].
  const PixelTheme({super.key, required this.data, required this.child});

  /// The theme.
  final PixelThemeData data;

  /// The subtree.
  final Widget child;

  /// Pixel's minimum tap targets: 32 by 32 for a finger, the height of its menu, navigation and menu bar rows, and
  /// 24 by 24 for a pointer. A part drawn smaller (a checkbox's box, a page
  /// dot, a field's key, a wheel's column) takes a tap over that much round
  /// its face; a part drawn at least that size keeps its size and spacing.
  /// [PixelTheme] declares them round the app unless a `RawTapTargetScope` above it
  /// declares the app's own, so an app raises them to a platform's
  /// guideline round its app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: PixelApp(...))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size.square(32));

  /// The theme in [context], its type made for the view; Pixel's by day when
  /// none is given.
  static PixelThemeData of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PixelThemeScope>()
          ?.resolved ??
      _fallback(context);

  static PixelThemeData _fallback(BuildContext context) {
    final base = PixelThemeData.day();
    return PixelThemeData._resolved(
      base,
      base.textTheme.resolve(
        PixelGrid.of(context),
        1,
        locale: Localizations.maybeLocaleOf(context),
      ),
    );
  }

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  /// The theme in [context] if one is given.
  static PixelThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PixelThemeScope>()?.resolved;

  /// [child] with the type of the theme in [context] no larger than
  /// [maxScaleFactor] times its unscaled size, as
  /// `MediaQuery.withClampedTextScaling` does for other text: for parts that
  /// lose their use at large sizes, such as a navigation bar's labels
  /// (Material stops those at 1.3). Sizes stay whole pixels.
  static Widget withClampedTextScaling({
    Key? key,
    double maxScaleFactor = double.infinity,
    required Widget child,
  }) =>
      _ClampedTextScale(key: key, maxScaleFactor: maxScaleFactor, child: child);

  @override
  Widget build(BuildContext context) {
    // Below a Pixel theme the ambient text scaler is none (the ladder is
    // already scaled), so a theme inside another keeps the outer one's scale.
    final outer = context
        .dependOnInheritedWidgetOfExactType<_PixelThemeScope>();
    final media = MediaQuery.of(context);
    final scale = (outer?.scale ?? 1) * media.textScaler.scale(20) / 20;
    return _scoped(context, data.reference, scale, child);
  }

  static Widget _scoped(
    BuildContext context,
    PixelThemeData reference,
    double scale,
    Widget child,
  ) {
    final media = MediaQuery.of(context);
    final grid = PixelGrid(devicePixelRatio: media.devicePixelRatio);
    final locale = Localizations.maybeLocaleOf(context);
    final resolved = PixelThemeData._resolved(
      reference,
      reference.textTheme.resolve(grid, scale, locale: locale),
    );
    final colors = reference.colors;
    final themed = _PixelThemeScope(
      resolved: resolved,
      scale: scale,
      child: PixelGridScope(
        grid: grid,
        child: MediaQuery(
          data: media.copyWith(textScaler: TextScaler.noScaling),
          child: IconTheme.merge(
            data: IconThemeData(color: colors.text, size: grid.art(12)),
            child: DefaultSelectionStyle(
              cursorColor: colors.text,
              selectionColor: colors.selection,
              child: DefaultTextStyle(
                style: resolved.textTheme.body.copyWith(color: colors.text),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
    // Pixel's floors, unless the app declared its own.
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelThemeData>('data', data));
  }
}

class _PixelThemeScope extends InheritedWidget
    with RawRebuildWhenSystemFontsChangeMixin {
  const _PixelThemeScope({
    required this.resolved,
    required this.scale,
    required super.child,
  });

  final PixelThemeData resolved;

  // The text scale the ladder was resolved at.
  final double scale;

  @override
  bool updateShouldNotify(_PixelThemeScope oldWidget) =>
      oldWidget.resolved != resolved || oldWidget.scale != scale;
}

class _ClampedTextScale extends StatelessWidget {
  const _ClampedTextScale({
    super.key,
    required this.maxScaleFactor,
    required this.child,
  });

  final double maxScaleFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outer = context
        .dependOnInheritedWidgetOfExactType<_PixelThemeScope>();
    if (outer == null || outer.scale <= maxScaleFactor) return child;
    return PixelTheme._scoped(
      context,
      outer.resolved.reference,
      maxScaleFactor,
      child,
    );
  }
}
