import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import 'colors.dart';
import 'style.dart';
import 'text_theme.dart';
import 'year.dart';

/// The theme: the colours, the text styles, the size of a pixel, and a style for
/// each kind of component.
///
/// ```dart
/// Win95Theme(data: Win95ThemeData.light(), child: const Settings())
/// ```
///
/// {@category Theme}
@immutable
class Win95ThemeData with Diagnosticable {
  /// A theme with the given values; what is null is this package's own in light mode.
  Win95ThemeData({
    this.colors = const Win95Colors.light(),
    Win95TextTheme? textTheme,
    this.pixelSize = 1,
    this.year = Win95Year.y1998,
    this.buttonStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.textFieldStyle,
    this.numberFieldStyle,
    this.selectStyle,
    this.listStyle,
    this.groupBoxStyle,
    this.tabStyle,
    this.menuStyle,
    this.scrollbarStyle,
    this.tableStyle,
    this.treeStyle,
    this.windowStyle,
    this.toolbarStyle,
    this.statusBarStyle,
    this.progressStyle,
    this.sliderStyle,
    this.tooltipStyle,
    this.switchStyle,
    this.listTileStyle,
    this.sectionHeaderStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.calendarStyle,
    this.linkStyle,
    this.chipStyle,
    this.avatarStyle,
    this.toastStyle,
    this.sheetStyle,
    this.skeletonStyle,
    this.statusViewStyle,
    this.bubbleStyle,
    this.chartStyle,
  }) : textTheme = textTheme ?? Win95TextTheme.standard(),
       _reference = null;

  /// This package's own theme in light mode.
  factory Win95ThemeData.light() => Win95ThemeData();

  /// This package's own theme in dark mode.
  factory Win95ThemeData.dark() =>
      Win95ThemeData(colors: const Win95Colors.dark());

  Win95ThemeData._resolved(Win95ThemeData reference, this.textTheme)
    : colors = reference.colors,
      pixelSize = reference.pixelSize,
      year = reference.year,
      buttonStyle = reference.buttonStyle,
      checkboxStyle = reference.checkboxStyle,
      radioStyle = reference.radioStyle,
      textFieldStyle = reference.textFieldStyle,
      numberFieldStyle = reference.numberFieldStyle,
      selectStyle = reference.selectStyle,
      listStyle = reference.listStyle,
      groupBoxStyle = reference.groupBoxStyle,
      tabStyle = reference.tabStyle,
      menuStyle = reference.menuStyle,
      scrollbarStyle = reference.scrollbarStyle,
      tableStyle = reference.tableStyle,
      treeStyle = reference.treeStyle,
      windowStyle = reference.windowStyle,
      toolbarStyle = reference.toolbarStyle,
      statusBarStyle = reference.statusBarStyle,
      progressStyle = reference.progressStyle,
      sliderStyle = reference.sliderStyle,
      tooltipStyle = reference.tooltipStyle,
      switchStyle = reference.switchStyle,
      listTileStyle = reference.listTileStyle,
      sectionHeaderStyle = reference.sectionHeaderStyle,
      appBarStyle = reference.appBarStyle,
      navigationStyle = reference.navigationStyle,
      calendarStyle = reference.calendarStyle,
      linkStyle = reference.linkStyle,
      chipStyle = reference.chipStyle,
      avatarStyle = reference.avatarStyle,
      toastStyle = reference.toastStyle,
      sheetStyle = reference.sheetStyle,
      skeletonStyle = reference.skeletonStyle,
      statusViewStyle = reference.statusViewStyle,
      bubbleStyle = reference.bubbleStyle,
      chartStyle = reference.chartStyle,
      _reference = reference;

  /// The colours.
  final Win95Colors colors;

  /// The text styles. [Win95Theme.of] gives them in the size for the screen and
  /// for the user's text size.
  final Win95TextTheme textTheme;

  /// The size of a pixel in logical pixels: 1 by default. Everything grows with
  /// it, text too.
  ///
  /// It is rounded to whole device pixels, so that all lines have the same
  /// width.
  final double pixelSize;

  /// The year of the system it follows, where two of them differ.
  final Win95Year year;

  /// The style of every [Win95Button] and [Win95IconButton].
  final Win95Style? buttonStyle;

  /// The style of every [Win95Checkbox].
  final Win95Style? checkboxStyle;

  /// The style of every [Win95Radio].
  final Win95Style? radioStyle;

  /// The style of every [Win95TextField]. The number field and the combobox use it too.
  final Win95Style? textFieldStyle;

  /// The style of every [Win95NumberField], for its two buttons.
  final Win95Style? numberFieldStyle;

  /// The style of every [Win95Select].
  final Win95Style? selectStyle;

  /// The style of every [Win95ListBox] and [Win95List], and of the list of a
  /// [Win95Select] and a [Win95Combobox].
  final Win95Style? listStyle;

  /// The style of every [Win95GroupBox].
  final Win95Style? groupBoxStyle;

  /// The style of the tabs of every [Win95Tabs].
  final Win95Style? tabStyle;

  /// The style of every menu and menu bar.
  final Win95Style? menuStyle;

  /// The style of every [Win95Scrollbar].
  final Win95Style? scrollbarStyle;

  /// The style of every [Win95Table].
  final Win95Style? tableStyle;

  /// The style of every [Win95Tree].
  final Win95Style? treeStyle;

  /// The style of every [Win95Window], [Win95Dialog], [Win95MessageBox] and
  /// [Win95Card].
  final Win95Style? windowStyle;

  /// The style of every [Win95Toolbar] and of the buttons on it.
  final Win95Style? toolbarStyle;

  /// The style of every [Win95StatusBar].
  final Win95Style? statusBarStyle;

  /// The style of every [Win95ProgressBar].
  final Win95Style? progressStyle;

  /// The style of every [Win95Slider].
  final Win95Style? sliderStyle;

  /// The style of every [Win95Tooltip].
  final Win95Style? tooltipStyle;

  /// The style of every [Win95Switch].
  final Win95Style? switchStyle;

  /// The style of every [Win95ListTile].
  final Win95Style? listTileStyle;

  /// The style of every [Win95SectionHeader].
  final Win95Style? sectionHeaderStyle;

  /// The style of every [Win95AppBar].
  final Win95Style? appBarStyle;

  /// The style of the destinations of every [Win95NavigationBar].
  final Win95Style? navigationStyle;

  /// The days of every [Win95Calendar], also of the one that a [Win95DateField]
  /// opens.
  final Win95Style? calendarStyle;

  /// The style of every [Win95Link].
  final Win95Style? linkStyle;

  /// The style of every [Win95Chip].
  final Win95Style? chipStyle;

  /// The style of every [Win95Avatar].
  final Win95Style? avatarStyle;

  /// The style of every message of [showWin95Toast].
  final Win95Style? toastStyle;

  /// The style of a [Win95Sheet].
  final Win95Style? sheetStyle;

  /// The style of a [Win95Skeleton].
  final Win95Style? skeletonStyle;

  /// The style of a [Win95StatusView].
  final Win95Style? statusViewStyle;

  /// The style of a [Win95ChatBubble].
  final Win95Style? bubbleStyle;

  /// The style of a [Win95BarChart].
  final Win95Style? chartStyle;

  // The theme as it was given, when this is one in the size for a screen.
  final Win95ThemeData? _reference;

  /// A copy with the given values replaced.
  Win95ThemeData copyWith({
    Win95Colors? colors,
    Win95TextTheme? textTheme,
    double? pixelSize,
    Win95Year? year,
    Win95Style? buttonStyle,
    Win95Style? checkboxStyle,
    Win95Style? radioStyle,
    Win95Style? textFieldStyle,
    Win95Style? numberFieldStyle,
    Win95Style? selectStyle,
    Win95Style? listStyle,
    Win95Style? groupBoxStyle,
    Win95Style? tabStyle,
    Win95Style? menuStyle,
    Win95Style? scrollbarStyle,
    Win95Style? tableStyle,
    Win95Style? treeStyle,
    Win95Style? windowStyle,
    Win95Style? toolbarStyle,
    Win95Style? statusBarStyle,
    Win95Style? progressStyle,
    Win95Style? sliderStyle,
    Win95Style? tooltipStyle,
    Win95Style? switchStyle,
    Win95Style? listTileStyle,
    Win95Style? sectionHeaderStyle,
    Win95Style? appBarStyle,
    Win95Style? navigationStyle,
    Win95Style? calendarStyle,
    Win95Style? linkStyle,
    Win95Style? chipStyle,
    Win95Style? avatarStyle,
    Win95Style? toastStyle,
    Win95Style? sheetStyle,
    Win95Style? skeletonStyle,
    Win95Style? statusViewStyle,
    Win95Style? bubbleStyle,
    Win95Style? chartStyle,
  }) {
    final base = _reference ?? this;
    return Win95ThemeData(
      colors: colors ?? base.colors,
      textTheme: textTheme ?? base.textTheme,
      pixelSize: pixelSize ?? base.pixelSize,
      year: year ?? base.year,
      buttonStyle: buttonStyle ?? base.buttonStyle,
      checkboxStyle: checkboxStyle ?? base.checkboxStyle,
      radioStyle: radioStyle ?? base.radioStyle,
      textFieldStyle: textFieldStyle ?? base.textFieldStyle,
      numberFieldStyle: numberFieldStyle ?? base.numberFieldStyle,
      selectStyle: selectStyle ?? base.selectStyle,
      listStyle: listStyle ?? base.listStyle,
      groupBoxStyle: groupBoxStyle ?? base.groupBoxStyle,
      tabStyle: tabStyle ?? base.tabStyle,
      menuStyle: menuStyle ?? base.menuStyle,
      scrollbarStyle: scrollbarStyle ?? base.scrollbarStyle,
      tableStyle: tableStyle ?? base.tableStyle,
      treeStyle: treeStyle ?? base.treeStyle,
      windowStyle: windowStyle ?? base.windowStyle,
      toolbarStyle: toolbarStyle ?? base.toolbarStyle,
      statusBarStyle: statusBarStyle ?? base.statusBarStyle,
      progressStyle: progressStyle ?? base.progressStyle,
      sliderStyle: sliderStyle ?? base.sliderStyle,
      tooltipStyle: tooltipStyle ?? base.tooltipStyle,
      switchStyle: switchStyle ?? base.switchStyle,
      listTileStyle: listTileStyle ?? base.listTileStyle,
      sectionHeaderStyle: sectionHeaderStyle ?? base.sectionHeaderStyle,
      appBarStyle: appBarStyle ?? base.appBarStyle,
      navigationStyle: navigationStyle ?? base.navigationStyle,
      calendarStyle: calendarStyle ?? base.calendarStyle,
      linkStyle: linkStyle ?? base.linkStyle,
      chipStyle: chipStyle ?? base.chipStyle,
      avatarStyle: avatarStyle ?? base.avatarStyle,
      toastStyle: toastStyle ?? base.toastStyle,
      sheetStyle: sheetStyle ?? base.sheetStyle,
      skeletonStyle: skeletonStyle ?? base.skeletonStyle,
      statusViewStyle: statusViewStyle ?? base.statusViewStyle,
      bubbleStyle: bubbleStyle ?? base.bubbleStyle,
      chartStyle: chartStyle ?? base.chartStyle,
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    pixelSize,
    year,
    buttonStyle,
    checkboxStyle,
    radioStyle,
    textFieldStyle,
    numberFieldStyle,
    selectStyle,
    listStyle,
    groupBoxStyle,
    tabStyle,
    menuStyle,
    scrollbarStyle,
    tableStyle,
    treeStyle,
    windowStyle,
    toolbarStyle,
    statusBarStyle,
    progressStyle,
    sliderStyle,
    tooltipStyle,
    switchStyle,
    listTileStyle,
    sectionHeaderStyle,
    appBarStyle,
    navigationStyle,
    calendarStyle,
    linkStyle,
    chipStyle,
    avatarStyle,
    toastStyle,
    sheetStyle,
    skeletonStyle,
    statusViewStyle,
    bubbleStyle,
    chartStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is Win95ThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Win95Colors>('colors', colors))
      ..add(DiagnosticsProperty<Win95TextTheme>('textTheme', textTheme))
      ..add(DoubleProperty('pixelSize', pixelSize, defaultValue: 1.0))
      ..add(EnumProperty('year', year, defaultValue: Win95Year.y1998))
      ..add(
        DiagnosticsProperty<Win95Style>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'checkboxStyle',
          checkboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'radioStyle',
          radioStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'textFieldStyle',
          textFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'numberFieldStyle',
          numberFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'selectStyle',
          selectStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'listStyle',
          listStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'groupBoxStyle',
          groupBoxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'tabStyle',
          tabStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'menuStyle',
          menuStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'scrollbarStyle',
          scrollbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'tableStyle',
          tableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'treeStyle',
          treeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'windowStyle',
          windowStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'toolbarStyle',
          toolbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'statusBarStyle',
          statusBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'progressStyle',
          progressStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'sliderStyle',
          sliderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'tooltipStyle',
          tooltipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'switchStyle',
          switchStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'listTileStyle',
          listTileStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'sectionHeaderStyle',
          sectionHeaderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'appBarStyle',
          appBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'navigationStyle',
          navigationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'calendarStyle',
          calendarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'linkStyle',
          linkStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'chipStyle',
          chipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'avatarStyle',
          avatarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'toastStyle',
          toastStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'sheetStyle',
          sheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'statusViewStyle',
          statusViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'bubbleStyle',
          bubbleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>(
          'chartStyle',
          chartStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives the widgets below it a [Win95ThemeData], the grid for the screen, and
/// text on it in this package's typeface.
///
/// {@category Theme}
class Win95Theme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const Win95Theme({super.key, required this.data, required this.child});

  /// The theme.
  final Win95ThemeData data;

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
  static Win95ThemeData of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_Win95ThemeScope>();
    if (scope != null) return scope.resolved;
    final base = Win95ThemeData.light();
    return Win95ThemeData._resolved(
      base,
      base.textTheme.resolve(
        Win95Grid.of(context),
        1,
        touched: isTouched(context),
      ),
    );
  }

  // How much larger or smaller the user has set the text.
  static double _textScaleOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_Win95ThemeScope>()?.scale ??
          1) *
      MediaQuery.textScalerOf(context).scale(20) /
      20;

  @override
  Widget build(BuildContext context) {
    final reference = data._reference ?? data;
    final media = MediaQuery.of(context);
    // A theme inside another keeps the outer one's scale.
    final scale = _textScaleOf(context);
    final grid = Win95Grid(
      pixelSize: reference.pixelSize,
      devicePixelRatio: media.devicePixelRatio,
    );
    final targets = RawTapTargets.maybeOf(context);
    final touched = !(targets ?? tapTargets).sizeOn().isEmpty;
    final resolved = Win95ThemeData._resolved(
      reference,
      reference.textTheme.resolve(grid, scale, touched: touched),
    );
    final colors = reference.colors;
    final themed = _Win95ThemeScope(
      resolved: resolved,
      scale: scale,
      child: Win95GridScope(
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
    // A held button goes up as a mouse leaves it, and down again as it comes
    // back. A finger covers the edge, and may go further.
    final pressed = RawPressReach.maybeOf(context) == null
        ? RawPressReachScope(
            reach: const RawPressReach.beyondEdge(20),
            child: themed,
          )
        : themed;
    return targets == null
        ? RawTapTargetScope(targets: tapTargets, child: pressed)
        : pressed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Win95ThemeData>('data', data));
  }
}

class _Win95ThemeScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _Win95ThemeScope({
    required this.resolved,
    required this.scale,
    required super.child,
  });

  final Win95ThemeData resolved;

  // The text scale that the styles have.
  final double scale;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      Win95Theme(data: resolved._reference ?? resolved, child: child);

  @override
  bool updateShouldNotify(_Win95ThemeScope oldWidget) =>
      oldWidget.resolved != resolved || oldWidget.scale != scale;
}
