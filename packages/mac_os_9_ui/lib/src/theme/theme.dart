import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import 'colors.dart';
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
  /// A theme with the given values; what is null is this package's own in light mode.
  MacOs9ThemeData({
    this.colors = const MacOs9Colors.light(),
    MacOs9TextTheme? textTheme,
    this.pixelSize = 1,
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
    this.skeletonStyle,
  }) : textTheme = textTheme ?? MacOs9TextTheme.standard(),
       _reference = null;

  /// This package's own theme in light mode.
  factory MacOs9ThemeData.light() => MacOs9ThemeData();

  /// This package's own theme in dark mode.
  factory MacOs9ThemeData.dark() =>
      MacOs9ThemeData(colors: const MacOs9Colors.dark());

  MacOs9ThemeData._resolved(MacOs9ThemeData reference, this.textTheme)
    : colors = reference.colors,
      pixelSize = reference.pixelSize,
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

  /// The style of every [MacOs9Skeleton].
  final MacOs9Style? skeletonStyle;

  // The theme as it was given, when this is one in the size for a screen.
  final MacOs9ThemeData? _reference;

  /// A copy with the given values replaced.
  MacOs9ThemeData copyWith({
    MacOs9Colors? colors,
    MacOs9TextTheme? textTheme,
    double? pixelSize,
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
    MacOs9Style? skeletonStyle,
  }) {
    final base = _reference ?? this;
    return MacOs9ThemeData(
      colors: colors ?? base.colors,
      textTheme: textTheme ?? base.textTheme,
      pixelSize: pixelSize ?? base.pixelSize,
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
      skeletonStyle: skeletonStyle ?? base.skeletonStyle,
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    pixelSize,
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
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives the widgets below it a [MacOs9ThemeData], the grid for the screen, and
/// text on it in this package's typeface.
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

  /// Whether a finger uses the app, and not a mouse, so that controls have room
  /// for one.
  static bool isTouched(BuildContext context) =>
      !RawTapTargets.of(context).sizeOn().isEmpty;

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
    final targets = RawTapTargets.maybeOf(context);
    final touched = !(targets ?? tapTargets).sizeOn().isEmpty;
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
    if (targets != null) return themed;
    // A held button lets go at its edge, and is pressed again when the pointer
    // comes back. A finger covers the edge, and may go further.
    return RawTapTargetScope(
      targets: tapTargets,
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
