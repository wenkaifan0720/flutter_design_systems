import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import 'colors.dart';
import 'device.dart';
import 'style.dart';
import 'text_theme.dart';

/// The theme: the colours, the text styles, the size of a pixel, and a style for
/// each kind of component.
///
/// ```dart
/// MacOs9Theme(
///   data: MacOs9ThemeData(
///     colors: MacOs9Colors.light(
///       accent: MacOs9Accent.from(const Color(0xFF66CC99)),
///     ),
///   ),
///   child: const Settings(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class MacOs9ThemeData with Diagnosticable {
  /// A theme with the given values; what is null is the standard in light mode.
  MacOs9ThemeData({
    this.colors = const MacOs9Colors.light(),
    MacOs9TextTheme? textTheme,
    this.pixelSize = 1,
    this.device,
    this.buttonStyle,
    this.bevelButtonStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.textFieldStyle,
    this.numberFieldStyle,
    this.groupBoxStyle,
    this.menuStyle,
    this.selectStyle,
    this.tabsStyle,
    this.listStyle,
    this.tableStyle,
    this.treeStyle,
    this.scrollbarStyle,
    this.windowStyle,
    this.progressStyle,
    this.sliderStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.sectionHeaderStyle,
    this.listTileStyle,
    this.avatarStyle,
    this.chipStyle,
    this.switchStyle,
    this.bubbleStyle,
    this.toastStyle,
    this.scaffoldStyle,
    this.tooltipStyle,
    this.sheetStyle,
    this.calendarStyle,
    this.chartStyle,
    this.statusViewStyle,
    this.segmentedControlStyle,
    this.toolbarStyle,
    this.kbdStyle,
    this.linkStyle,
    this.confirmStyle,
    this.tagStyle,
    this.ratingStyle,
    this.dropZoneStyle,
    this.popoverStyle,
    this.valuePickerStyle,
    this.colorPickerStyle,
    this.bannerStyle,
    this.codeBlockStyle,
    this.commandPaletteStyle,
    this.wizardStyle,
    this.descriptionListStyle,
    this.mediaStyle,
    this.timelineStyle,
    this.accordionStyle,
    this.animatedRowsStyle,
    this.boardStyle,
    this.carouselStyle,
    this.followEndStyle,
    this.soundBarsStyle,
    this.swipeActionsStyle,
    this.tourStyle,
    this.refreshIndicatorStyle,
    this.swapStyle,
    this.counterStyle,
    this.meterStyle,
    this.statStyle,
    this.navigationDrawerStyle,
    this.navigationRailStyle,
    this.skeletonStyle,
  }) : textTheme = textTheme ?? MacOs9TextTheme.standard(),
       _reference = null;

  /// The standard theme in light mode.
  factory MacOs9ThemeData.light() => MacOs9ThemeData();

  /// The standard theme in dark mode.
  factory MacOs9ThemeData.dark() =>
      MacOs9ThemeData(colors: const MacOs9Colors.dark());

  MacOs9ThemeData._resolved(MacOs9ThemeData reference, this.textTheme)
    : colors = reference.colors,
      pixelSize = reference.pixelSize,
      device = reference.device,
      buttonStyle = reference.buttonStyle,
      bevelButtonStyle = reference.bevelButtonStyle,
      checkboxStyle = reference.checkboxStyle,
      radioStyle = reference.radioStyle,
      textFieldStyle = reference.textFieldStyle,
      numberFieldStyle = reference.numberFieldStyle,
      groupBoxStyle = reference.groupBoxStyle,
      menuStyle = reference.menuStyle,
      selectStyle = reference.selectStyle,
      tabsStyle = reference.tabsStyle,
      listStyle = reference.listStyle,
      tableStyle = reference.tableStyle,
      treeStyle = reference.treeStyle,
      scrollbarStyle = reference.scrollbarStyle,
      windowStyle = reference.windowStyle,
      progressStyle = reference.progressStyle,
      sliderStyle = reference.sliderStyle,
      appBarStyle = reference.appBarStyle,
      navigationStyle = reference.navigationStyle,
      sectionHeaderStyle = reference.sectionHeaderStyle,
      listTileStyle = reference.listTileStyle,
      avatarStyle = reference.avatarStyle,
      chipStyle = reference.chipStyle,
      switchStyle = reference.switchStyle,
      bubbleStyle = reference.bubbleStyle,
      toastStyle = reference.toastStyle,
      scaffoldStyle = reference.scaffoldStyle,
      tooltipStyle = reference.tooltipStyle,
      sheetStyle = reference.sheetStyle,
      calendarStyle = reference.calendarStyle,
      chartStyle = reference.chartStyle,
      statusViewStyle = reference.statusViewStyle,
      segmentedControlStyle = reference.segmentedControlStyle,
      toolbarStyle = reference.toolbarStyle,
      kbdStyle = reference.kbdStyle,
      linkStyle = reference.linkStyle,
      confirmStyle = reference.confirmStyle,
      tagStyle = reference.tagStyle,
      ratingStyle = reference.ratingStyle,
      dropZoneStyle = reference.dropZoneStyle,
      popoverStyle = reference.popoverStyle,
      valuePickerStyle = reference.valuePickerStyle,
      colorPickerStyle = reference.colorPickerStyle,
      bannerStyle = reference.bannerStyle,
      codeBlockStyle = reference.codeBlockStyle,
      commandPaletteStyle = reference.commandPaletteStyle,
      wizardStyle = reference.wizardStyle,
      descriptionListStyle = reference.descriptionListStyle,
      mediaStyle = reference.mediaStyle,
      timelineStyle = reference.timelineStyle,
      accordionStyle = reference.accordionStyle,
      animatedRowsStyle = reference.animatedRowsStyle,
      boardStyle = reference.boardStyle,
      carouselStyle = reference.carouselStyle,
      followEndStyle = reference.followEndStyle,
      soundBarsStyle = reference.soundBarsStyle,
      swipeActionsStyle = reference.swipeActionsStyle,
      tourStyle = reference.tourStyle,
      refreshIndicatorStyle = reference.refreshIndicatorStyle,
      swapStyle = reference.swapStyle,
      counterStyle = reference.counterStyle,
      meterStyle = reference.meterStyle,
      statStyle = reference.statStyle,
      navigationDrawerStyle = reference.navigationDrawerStyle,
      navigationRailStyle = reference.navigationRailStyle,
      skeletonStyle = reference.skeletonStyle,
      _reference = reference;

  /// The colours.
  final MacOs9Colors colors;

  /// The text styles. [MacOs9Theme.of] gives them in the size for the screen and
  /// for the user's text size.
  final MacOs9TextTheme textTheme;

  /// The size of a pixel in logical pixels: 1 by default. Everything grows with
  /// it, text too.
  ///
  /// It is rounded to whole device pixels, so that all lines have the same
  /// width.
  final double pixelSize;

  /// The device that the components are made for: a computer, or a phone and a
  /// tablet. When null, it is the one that the app runs on.
  final MacOs9Device? device;

  /// The style of every [MacOs9Button].
  final MacOs9Style? buttonStyle;

  /// The style of every [MacOs9BevelButton].
  final MacOs9Style? bevelButtonStyle;

  /// The style of every [MacOs9Checkbox].
  final MacOs9Style? checkboxStyle;

  /// The style of every [MacOs9Radio].
  final MacOs9Style? radioStyle;

  /// The style of every [MacOs9TextField]. The number field uses it too.
  final MacOs9Style? textFieldStyle;

  /// The style of every [MacOs9NumberField], for its two arrows.
  final MacOs9Style? numberFieldStyle;

  /// The style of every [MacOs9GroupBox].
  final MacOs9Style? groupBoxStyle;

  /// The style of the menus and of the [MacOs9MenuBar].
  final MacOs9Style? menuStyle;

  /// The style of every [MacOs9Select].
  final MacOs9Style? selectStyle;

  /// The style of every [MacOs9Tabs].
  final MacOs9Style? tabsStyle;

  /// The style of every [MacOs9ListBox].
  final MacOs9Style? listStyle;

  /// The style of every [MacOs9Table].
  final MacOs9Style? tableStyle;

  /// The style of every [MacOs9Tree].
  final MacOs9Style? treeStyle;

  /// The style of every [MacOs9Scrollbar].
  final MacOs9Style? scrollbarStyle;

  /// The style of every [MacOs9Window], [MacOs9Dialog] and [MacOs9Alert].
  final MacOs9Style? windowStyle;

  /// The style of every [MacOs9ProgressBar].
  final MacOs9Style? progressStyle;

  /// The style of every [MacOs9Slider].
  final MacOs9Style? sliderStyle;

  /// The style of every [MacOs9AppBar].
  final MacOs9Style? appBarStyle;

  /// The style of the destinations of every [MacOs9NavigationBar].
  final MacOs9Style? navigationStyle;

  /// The style of every [MacOs9SectionHeader].
  final MacOs9Style? sectionHeaderStyle;

  /// The style of every [MacOs9ListTile].
  final MacOs9Style? listTileStyle;

  /// The style of every [MacOs9Avatar].
  final MacOs9Style? avatarStyle;

  /// The style of every [MacOs9Chip].
  final MacOs9Style? chipStyle;

  /// The style of every [MacOs9Switch].
  final MacOs9Style? switchStyle;

  /// The style of every [MacOs9ChatBubble].
  final MacOs9Style? bubbleStyle;

  /// The style of every message of [showMacOs9Toast].
  final MacOs9Style? toastStyle;

  /// The style of every [MacOs9Scaffold].
  final MacOs9Style? scaffoldStyle;

  /// The style of every [MacOs9Tooltip].
  final MacOs9Style? tooltipStyle;

  /// The style of every [MacOs9Sheet].
  final MacOs9Style? sheetStyle;

  /// The style of every [MacOs9Calendar].
  final MacOs9Style? calendarStyle;

  /// The style of every [MacOs9BarChart].
  final MacOs9Style? chartStyle;

  /// The style of every [MacOs9StatusView].
  final MacOs9Style? statusViewStyle;

  /// The style of a [MacOs9SegmentedControl] and a [MacOs9ToggleGroup].
  final MacOs9Style? segmentedControlStyle;

  /// The style of a [MacOs9Toolbar].
  final MacOs9Style? toolbarStyle;

  /// The style of a [MacOs9Kbd].
  final MacOs9Style? kbdStyle;

  /// The style of a [MacOs9Link].
  final MacOs9Style? linkStyle;

  /// The style of a [MacOs9SlideToConfirm] and a [MacOs9HoldToConfirm].
  final MacOs9Style? confirmStyle;

  /// The style of the tags in a [MacOs9TagInput].
  final MacOs9Style? tagStyle;

  /// The style of a [MacOs9Rating].
  final MacOs9Style? ratingStyle;

  /// The style of a [MacOs9DropZone].
  final MacOs9Style? dropZoneStyle;

  /// The style of a [MacOs9Popover].
  final MacOs9Style? popoverStyle;

  /// The style of a [MacOs9WheelPicker], a [MacOs9RulerPicker] and a [MacOs9DialPicker].
  final MacOs9Style? valuePickerStyle;

  /// The style of a [MacOs9ColorPicker].
  final MacOs9Style? colorPickerStyle;

  /// How [MacOs9Banner]s look.
  final MacOs9Style? bannerStyle;

  /// How [MacOs9CodeBlock]s look.
  final MacOs9Style? codeBlockStyle;

  /// How [MacOs9CommandPalette]s look.
  final MacOs9Style? commandPaletteStyle;

  /// The style of every [MacOs9Wizard].
  final MacOs9Style? wizardStyle;

  /// How the values of [MacOs9DescriptionList]s look.
  final MacOs9Style? descriptionListStyle;

  /// How [MacOs9Media] and [MacOs9Thumbnail]s look.
  final MacOs9Style? mediaStyle;

  /// How the titles of [MacOs9Timeline]s look.
  final MacOs9Style? timelineStyle;

  /// How [MacOs9Accordion]s look.
  final MacOs9Style? accordionStyle;

  /// How [MacOs9AnimatedRows] move.
  final MacOs9Style? animatedRowsStyle;

  /// How [MacOs9Board]s look.
  final MacOs9Style? boardStyle;

  /// How [MacOs9CarouselView]s look.
  final MacOs9Style? carouselStyle;

  /// How the button of a [MacOs9FollowEnd] looks.
  final MacOs9Style? followEndStyle;

  /// How [MacOs9SoundBars] look.
  final MacOs9Style? soundBarsStyle;

  /// How the buttons of [MacOs9SwipeActions] look.
  final MacOs9Style? swipeActionsStyle;

  /// How the steps of a [MacOs9Tour] look.
  final MacOs9Style? tourStyle;

  /// How a [MacOs9RefreshIndicator] looks.
  final MacOs9Style? refreshIndicatorStyle;

  /// How a [MacOs9Swap] changes.
  final MacOs9Style? swapStyle;

  /// How a [MacOs9Counter] changes.
  final MacOs9Style? counterStyle;

  /// How [MacOs9Meter]s look.
  final MacOs9Style? meterStyle;

  /// How [MacOs9Stat]s look.
  final MacOs9Style? statStyle;

  /// How [MacOs9NavigationDrawer]s look.
  final MacOs9Style? navigationDrawerStyle;

  /// How [MacOs9NavigationRail]s look.
  final MacOs9Style? navigationRailStyle;

  /// The style of every [MacOs9Skeleton].
  final MacOs9Style? skeletonStyle;

  // The theme as it was given, when this is one in the size for a screen.
  final MacOs9ThemeData? _reference;

  /// A copy with the given values replaced.
  MacOs9ThemeData copyWith({
    MacOs9Colors? colors,
    MacOs9TextTheme? textTheme,
    double? pixelSize,
    MacOs9Device? device,
    MacOs9Style? buttonStyle,
    MacOs9Style? bevelButtonStyle,
    MacOs9Style? checkboxStyle,
    MacOs9Style? radioStyle,
    MacOs9Style? textFieldStyle,
    MacOs9Style? numberFieldStyle,
    MacOs9Style? groupBoxStyle,
    MacOs9Style? menuStyle,
    MacOs9Style? selectStyle,
    MacOs9Style? tabsStyle,
    MacOs9Style? listStyle,
    MacOs9Style? tableStyle,
    MacOs9Style? treeStyle,
    MacOs9Style? scrollbarStyle,
    MacOs9Style? windowStyle,
    MacOs9Style? progressStyle,
    MacOs9Style? sliderStyle,
    MacOs9Style? appBarStyle,
    MacOs9Style? navigationStyle,
    MacOs9Style? sectionHeaderStyle,
    MacOs9Style? listTileStyle,
    MacOs9Style? avatarStyle,
    MacOs9Style? chipStyle,
    MacOs9Style? switchStyle,
    MacOs9Style? bubbleStyle,
    MacOs9Style? toastStyle,
    MacOs9Style? scaffoldStyle,
    MacOs9Style? tooltipStyle,
    MacOs9Style? sheetStyle,
    MacOs9Style? calendarStyle,
    MacOs9Style? chartStyle,
    MacOs9Style? statusViewStyle,
    MacOs9Style? segmentedControlStyle,
    MacOs9Style? toolbarStyle,
    MacOs9Style? kbdStyle,
    MacOs9Style? linkStyle,
    MacOs9Style? confirmStyle,
    MacOs9Style? tagStyle,
    MacOs9Style? ratingStyle,
    MacOs9Style? dropZoneStyle,
    MacOs9Style? popoverStyle,
    MacOs9Style? valuePickerStyle,
    MacOs9Style? colorPickerStyle,
    MacOs9Style? bannerStyle,
    MacOs9Style? codeBlockStyle,
    MacOs9Style? commandPaletteStyle,
    MacOs9Style? wizardStyle,
    MacOs9Style? descriptionListStyle,
    MacOs9Style? mediaStyle,
    MacOs9Style? timelineStyle,
    MacOs9Style? accordionStyle,
    MacOs9Style? animatedRowsStyle,
    MacOs9Style? boardStyle,
    MacOs9Style? carouselStyle,
    MacOs9Style? followEndStyle,
    MacOs9Style? soundBarsStyle,
    MacOs9Style? swipeActionsStyle,
    MacOs9Style? tourStyle,
    MacOs9Style? refreshIndicatorStyle,
    MacOs9Style? swapStyle,
    MacOs9Style? counterStyle,
    MacOs9Style? meterStyle,
    MacOs9Style? statStyle,
    MacOs9Style? navigationDrawerStyle,
    MacOs9Style? navigationRailStyle,
    MacOs9Style? skeletonStyle,
  }) {
    final base = _reference ?? this;
    return MacOs9ThemeData(
      colors: colors ?? base.colors,
      textTheme: textTheme ?? base.textTheme,
      pixelSize: pixelSize ?? base.pixelSize,
      device: device ?? base.device,
      buttonStyle: buttonStyle ?? base.buttonStyle,
      bevelButtonStyle: bevelButtonStyle ?? base.bevelButtonStyle,
      checkboxStyle: checkboxStyle ?? base.checkboxStyle,
      radioStyle: radioStyle ?? base.radioStyle,
      textFieldStyle: textFieldStyle ?? base.textFieldStyle,
      numberFieldStyle: numberFieldStyle ?? base.numberFieldStyle,
      groupBoxStyle: groupBoxStyle ?? base.groupBoxStyle,
      menuStyle: menuStyle ?? base.menuStyle,
      selectStyle: selectStyle ?? base.selectStyle,
      tabsStyle: tabsStyle ?? base.tabsStyle,
      listStyle: listStyle ?? base.listStyle,
      tableStyle: tableStyle ?? base.tableStyle,
      treeStyle: treeStyle ?? base.treeStyle,
      scrollbarStyle: scrollbarStyle ?? base.scrollbarStyle,
      windowStyle: windowStyle ?? base.windowStyle,
      progressStyle: progressStyle ?? base.progressStyle,
      sliderStyle: sliderStyle ?? base.sliderStyle,
      appBarStyle: appBarStyle ?? base.appBarStyle,
      navigationStyle: navigationStyle ?? base.navigationStyle,
      sectionHeaderStyle: sectionHeaderStyle ?? base.sectionHeaderStyle,
      listTileStyle: listTileStyle ?? base.listTileStyle,
      avatarStyle: avatarStyle ?? base.avatarStyle,
      chipStyle: chipStyle ?? base.chipStyle,
      switchStyle: switchStyle ?? base.switchStyle,
      bubbleStyle: bubbleStyle ?? base.bubbleStyle,
      toastStyle: toastStyle ?? base.toastStyle,
      scaffoldStyle: scaffoldStyle ?? base.scaffoldStyle,
      tooltipStyle: tooltipStyle ?? base.tooltipStyle,
      sheetStyle: sheetStyle ?? base.sheetStyle,
      calendarStyle: calendarStyle ?? base.calendarStyle,
      chartStyle: chartStyle ?? base.chartStyle,
      statusViewStyle: statusViewStyle ?? base.statusViewStyle,
      segmentedControlStyle:
          segmentedControlStyle ?? base.segmentedControlStyle,
      toolbarStyle: toolbarStyle ?? base.toolbarStyle,
      kbdStyle: kbdStyle ?? base.kbdStyle,
      linkStyle: linkStyle ?? base.linkStyle,
      confirmStyle: confirmStyle ?? base.confirmStyle,
      tagStyle: tagStyle ?? base.tagStyle,
      ratingStyle: ratingStyle ?? base.ratingStyle,
      dropZoneStyle: dropZoneStyle ?? base.dropZoneStyle,
      popoverStyle: popoverStyle ?? base.popoverStyle,
      valuePickerStyle: valuePickerStyle ?? base.valuePickerStyle,
      colorPickerStyle: colorPickerStyle ?? base.colorPickerStyle,
      bannerStyle: bannerStyle ?? base.bannerStyle,
      codeBlockStyle: codeBlockStyle ?? base.codeBlockStyle,
      commandPaletteStyle: commandPaletteStyle ?? base.commandPaletteStyle,
      wizardStyle: wizardStyle ?? base.wizardStyle,
      descriptionListStyle: descriptionListStyle ?? base.descriptionListStyle,
      mediaStyle: mediaStyle ?? base.mediaStyle,
      timelineStyle: timelineStyle ?? base.timelineStyle,
      accordionStyle: accordionStyle ?? base.accordionStyle,
      animatedRowsStyle: animatedRowsStyle ?? base.animatedRowsStyle,
      boardStyle: boardStyle ?? base.boardStyle,
      carouselStyle: carouselStyle ?? base.carouselStyle,
      followEndStyle: followEndStyle ?? base.followEndStyle,
      soundBarsStyle: soundBarsStyle ?? base.soundBarsStyle,
      swipeActionsStyle: swipeActionsStyle ?? base.swipeActionsStyle,
      tourStyle: tourStyle ?? base.tourStyle,
      refreshIndicatorStyle:
          refreshIndicatorStyle ?? base.refreshIndicatorStyle,
      swapStyle: swapStyle ?? base.swapStyle,
      counterStyle: counterStyle ?? base.counterStyle,
      meterStyle: meterStyle ?? base.meterStyle,
      statStyle: statStyle ?? base.statStyle,
      navigationDrawerStyle:
          navigationDrawerStyle ?? base.navigationDrawerStyle,
      navigationRailStyle: navigationRailStyle ?? base.navigationRailStyle,
      skeletonStyle: skeletonStyle ?? base.skeletonStyle,
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    pixelSize,
    device,
    buttonStyle,
    bevelButtonStyle,
    checkboxStyle,
    radioStyle,
    textFieldStyle,
    numberFieldStyle,
    groupBoxStyle,
    menuStyle,
    selectStyle,
    tabsStyle,
    listStyle,
    tableStyle,
    treeStyle,
    scrollbarStyle,
    windowStyle,
    progressStyle,
    sliderStyle,
    appBarStyle,
    navigationStyle,
    sectionHeaderStyle,
    listTileStyle,
    avatarStyle,
    chipStyle,
    switchStyle,
    bubbleStyle,
    toastStyle,
    scaffoldStyle,
    tooltipStyle,
    sheetStyle,
    calendarStyle,
    chartStyle,
    statusViewStyle,
    segmentedControlStyle,
    toolbarStyle,
    kbdStyle,
    linkStyle,
    confirmStyle,
    tagStyle,
    ratingStyle,
    dropZoneStyle,
    popoverStyle,
    valuePickerStyle,
    colorPickerStyle,
    bannerStyle,
    codeBlockStyle,
    commandPaletteStyle,
    wizardStyle,
    descriptionListStyle,
    mediaStyle,
    timelineStyle,
    accordionStyle,
    animatedRowsStyle,
    boardStyle,
    carouselStyle,
    followEndStyle,
    soundBarsStyle,
    swipeActionsStyle,
    tourStyle,
    refreshIndicatorStyle,
    swapStyle,
    counterStyle,
    meterStyle,
    statStyle,
    navigationDrawerStyle,
    navigationRailStyle,
    skeletonStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is MacOs9ThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<MacOs9Colors>('colors', colors))
      ..add(DiagnosticsProperty<MacOs9TextTheme>('textTheme', textTheme))
      ..add(DoubleProperty('pixelSize', pixelSize, defaultValue: 1.0))
      ..add(EnumProperty<MacOs9Device>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'bevelButtonStyle',
          bevelButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'checkboxStyle',
          checkboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'radioStyle',
          radioStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'textFieldStyle',
          textFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'numberFieldStyle',
          numberFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'groupBoxStyle',
          groupBoxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'menuStyle',
          menuStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'selectStyle',
          selectStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'tabsStyle',
          tabsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'listStyle',
          listStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'tableStyle',
          tableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'treeStyle',
          treeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'scrollbarStyle',
          scrollbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'windowStyle',
          windowStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'progressStyle',
          progressStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'sliderStyle',
          sliderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'appBarStyle',
          appBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'navigationStyle',
          navigationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'sectionHeaderStyle',
          sectionHeaderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'listTileStyle',
          listTileStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'avatarStyle',
          avatarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'chipStyle',
          chipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'switchStyle',
          switchStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'bubbleStyle',
          bubbleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'toastStyle',
          toastStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'scaffoldStyle',
          scaffoldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'tooltipStyle',
          tooltipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'sheetStyle',
          sheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'calendarStyle',
          calendarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'chartStyle',
          chartStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'statusViewStyle',
          statusViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'segmentedControlStyle',
          segmentedControlStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'toolbarStyle',
          toolbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'kbdStyle',
          kbdStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'linkStyle',
          linkStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'confirmStyle',
          confirmStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'tagStyle',
          tagStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'ratingStyle',
          ratingStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'dropZoneStyle',
          dropZoneStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'popoverStyle',
          popoverStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'valuePickerStyle',
          valuePickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'colorPickerStyle',
          colorPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'bannerStyle',
          bannerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'codeBlockStyle',
          codeBlockStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'commandPaletteStyle',
          commandPaletteStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'wizardStyle',
          wizardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'descriptionListStyle',
          descriptionListStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'mediaStyle',
          mediaStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'timelineStyle',
          timelineStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'accordionStyle',
          accordionStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'animatedRowsStyle',
          animatedRowsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'boardStyle',
          boardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'carouselStyle',
          carouselStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'followEndStyle',
          followEndStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'soundBarsStyle',
          soundBarsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'swipeActionsStyle',
          swipeActionsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'tourStyle',
          tourStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'refreshIndicatorStyle',
          refreshIndicatorStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'swapStyle',
          swapStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'counterStyle',
          counterStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'meterStyle',
          meterStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'statStyle',
          statStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'navigationDrawerStyle',
          navigationDrawerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'navigationRailStyle',
          navigationRailStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>(
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives the widgets below it a [MacOs9ThemeData], the grid for the screen, and
/// text on it in the package's typeface.
///
/// {@category Theme}
class MacOs9Theme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const MacOs9Theme({super.key, required this.data, required this.child});

  /// The theme.
  final MacOs9ThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  /// The smallest area of a control that can be pressed: 40 by 40 with a finger,
  /// and with a mouse just what is drawn.
  static const RawTapTargets tapTargets = RawTapTargets(pointer: Size.zero);

  /// Whether controls have room for a finger: by [MacOs9ThemeData.device], or else on
  /// a phone and a tablet.
  static bool isTouched(BuildContext context) =>
      RawTapTargets.of(context).inputOn() == RawInput.touch;

  /// The theme above [context]; the light one when there is none.
  static MacOs9ThemeData of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_MacOs9ThemeScope>();
    if (scope != null) return scope.resolved;
    final base = MacOs9ThemeData.light();
    return MacOs9ThemeData._resolved(
      base,
      base.textTheme.resolve(
        MacOs9Grid.of(context),
        1,
        touched: isTouched(context),
      ),
    );
  }

  // How much larger or smaller the user has set the text.
  static double _textScaleOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_MacOs9ThemeScope>()?.scale ??
          1) *
      MediaQuery.textScalerOf(context).scale(20) /
      20;

  @override
  Widget build(BuildContext context) {
    final reference = data._reference ?? data;
    final media = MediaQuery.of(context);
    // A theme inside another keeps the outer one's scale.
    final scale = _textScaleOf(context);
    final grid = MacOs9Grid(
      pixelSize: reference.pixelSize,
      devicePixelRatio: media.devicePixelRatio,
    );
    final above = RawTapTargets.maybeOf(context);
    final targets = (above ?? tapTargets).copyWith(
      input: reference.device?.input,
    );
    final touched =
        targets.inputOn(RawPlatformScope.maybeOf(context)) == RawInput.touch;
    final resolved = MacOs9ThemeData._resolved(
      reference,
      reference.textTheme.resolve(grid, scale, touched: touched),
    );
    final colors = reference.colors;
    final themed = _MacOs9ThemeScope(
      resolved: resolved,
      scale: scale,
      child: MacOs9GridScope(
        grid: grid,
        // The text styles are in the user's size already.
        child: MediaQuery(
          data: media.copyWith(textScaler: TextScaler.noScaling),
          child: DefaultTextStyle(
            style: resolved.textTheme.body.copyWith(color: colors.text),
            child: child,
          ),
        ),
      ),
    );
    if (above != null) {
      return reference.device == null
          ? themed
          : RawTapTargetScope(targets: targets, child: themed);
    }
    // A held button lets go at its edge, and is pressed again when the pointer
    // comes back. A finger covers the edge, and may go further.
    return RawTapTargetScope(
      targets: targets,
      child: RawPressReachScope(
        reach: const RawPressReach.beyondEdge(20),
        child: themed,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<MacOs9ThemeData>('data', data));
  }
}

class _MacOs9ThemeScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _MacOs9ThemeScope({
    required this.resolved,
    required this.scale,
    required super.child,
  });

  final MacOs9ThemeData resolved;

  // The text scale that the styles have.
  final double scale;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      MacOs9Theme(data: resolved._reference ?? resolved, child: child);

  @override
  bool updateShouldNotify(_MacOs9ThemeScope oldWidget) =>
      oldWidget.resolved != resolved || oldWidget.scale != scale;
}
