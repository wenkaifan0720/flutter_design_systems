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
/// WinXpTheme(data: WinXpThemeData.light(), child: const Settings())
/// ```
///
/// {@category Theme}
@immutable
class WinXpThemeData with Diagnosticable {
  /// A theme with the given values; what is null is this package's own in light mode.
  WinXpThemeData({
    this.colors = const WinXpColors.light(),
    WinXpTextTheme? textTheme,
    this.pixelSize = 1,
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
    this.toolbarStyle,
    this.statusBarStyle,
    this.progressStyle,
    this.sliderStyle,
    this.windowStyle,
    this.tooltipStyle,
    this.sidebarStyle,
    this.sectionHeaderStyle,
    this.taskbarStyle,
    this.switchStyle,
    this.listTileStyle,
    this.cardStyle,
    this.calendarStyle,
    this.linkStyle,
    this.chipStyle,
    this.avatarStyle,
    this.bubbleStyle,
    this.toastStyle,
    this.skeletonStyle,
    this.statusViewStyle,
    this.chartStyle,
  }) : textTheme = textTheme ?? WinXpTextTheme.standard(),
       _reference = null;

  /// This package's own theme in light mode.
  factory WinXpThemeData.light() => WinXpThemeData();

  /// This package's own theme in dark mode.
  factory WinXpThemeData.dark() =>
      WinXpThemeData(colors: const WinXpColors.dark());

  WinXpThemeData._resolved(WinXpThemeData reference, this.textTheme)
    : colors = reference.colors,
      pixelSize = reference.pixelSize,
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
      toolbarStyle = reference.toolbarStyle,
      statusBarStyle = reference.statusBarStyle,
      progressStyle = reference.progressStyle,
      sliderStyle = reference.sliderStyle,
      windowStyle = reference.windowStyle,
      tooltipStyle = reference.tooltipStyle,
      sidebarStyle = reference.sidebarStyle,
      sectionHeaderStyle = reference.sectionHeaderStyle,
      taskbarStyle = reference.taskbarStyle,
      switchStyle = reference.switchStyle,
      listTileStyle = reference.listTileStyle,
      cardStyle = reference.cardStyle,
      calendarStyle = reference.calendarStyle,
      linkStyle = reference.linkStyle,
      chipStyle = reference.chipStyle,
      avatarStyle = reference.avatarStyle,
      bubbleStyle = reference.bubbleStyle,
      toastStyle = reference.toastStyle,
      skeletonStyle = reference.skeletonStyle,
      statusViewStyle = reference.statusViewStyle,
      chartStyle = reference.chartStyle,
      _reference = reference;

  /// The colours.
  final WinXpColors colors;

  /// The text styles. [WinXpTheme.of] gives them in the size for the screen and
  /// for the user's text size.
  final WinXpTextTheme textTheme;

  /// The size of a pixel in logical pixels: 1 by default. Everything grows with
  /// it, text too.
  ///
  /// It is rounded to whole device pixels, so that all lines have the same
  /// width.
  final double pixelSize;

  /// The style of every [WinXpButton].
  final WinXpStyle? buttonStyle;

  /// The style of every [WinXpCheckbox].
  final WinXpStyle? checkboxStyle;

  /// The style of every [WinXpRadio].
  final WinXpStyle? radioStyle;

  /// The style of every [WinXpTextField]. The number field and the combobox use it too.
  final WinXpStyle? textFieldStyle;

  /// The style of every [WinXpNumberField], for its two buttons.
  final WinXpStyle? numberFieldStyle;

  /// The style of every [WinXpSelect].
  final WinXpStyle? selectStyle;

  /// The style of the list of a [WinXpSelect] and a [WinXpCombobox].
  final WinXpStyle? listStyle;

  /// The style of every [WinXpGroupBox].
  final WinXpStyle? groupBoxStyle;

  /// The style of the tabs of every [WinXpTabs].
  final WinXpStyle? tabStyle;

  /// The style of every menu and menu bar.
  final WinXpStyle? menuStyle;

  /// The style of every [WinXpScrollbar].
  final WinXpStyle? scrollbarStyle;

  /// The style of every [WinXpTable].
  final WinXpStyle? tableStyle;

  /// The style of every [WinXpTree].
  final WinXpStyle? treeStyle;

  /// The style of every [WinXpToolbar] and of the buttons on it.
  final WinXpStyle? toolbarStyle;

  /// The style of every [WinXpStatusBar].
  final WinXpStyle? statusBarStyle;

  /// The style of every [WinXpProgressBar].
  final WinXpStyle? progressStyle;

  /// The style of every [WinXpSlider].
  final WinXpStyle? sliderStyle;

  /// The style of every [WinXpWindow], [WinXpDialog] and
  /// [WinXpMessageBox].
  final WinXpStyle? windowStyle;

  /// The style of every [WinXpTooltip].
  final WinXpStyle? tooltipStyle;

  /// The style of every [WinXpSidebar] and of the boxes in it.
  final WinXpStyle? sidebarStyle;

  /// The style of every [WinXpSectionHeader].
  final WinXpStyle? sectionHeaderStyle;

  /// The style of every [WinXpTaskbar] and of the buttons on it.
  final WinXpStyle? taskbarStyle;

  /// The style of every [WinXpSwitch].
  final WinXpStyle? switchStyle;

  /// The style of every [WinXpListTile].
  final WinXpStyle? listTileStyle;

  /// The style of every [WinXpCard].
  final WinXpStyle? cardStyle;

  /// The style of the days of every [WinXpCalendar].
  final WinXpStyle? calendarStyle;

  /// The style of every [WinXpLink].
  final WinXpStyle? linkStyle;

  /// The style of every [WinXpChip].
  final WinXpStyle? chipStyle;

  /// The style of every [WinXpAvatar].
  final WinXpStyle? avatarStyle;

  /// The style of every [WinXpChatBubble].
  final WinXpStyle? bubbleStyle;

  /// The style of every message of [showWinXpToast].
  final WinXpStyle? toastStyle;

  /// The style of every [WinXpSkeleton].
  final WinXpStyle? skeletonStyle;

  /// The style of every [WinXpStatusView].
  final WinXpStyle? statusViewStyle;

  /// The style of every [WinXpBarChart].
  final WinXpStyle? chartStyle;

  // The theme as it was given, when this is one in the size for a screen.
  final WinXpThemeData? _reference;

  /// A copy with the given values replaced.
  WinXpThemeData copyWith({
    WinXpColors? colors,
    WinXpTextTheme? textTheme,
    double? pixelSize,
    WinXpStyle? buttonStyle,
    WinXpStyle? checkboxStyle,
    WinXpStyle? radioStyle,
    WinXpStyle? textFieldStyle,
    WinXpStyle? numberFieldStyle,
    WinXpStyle? selectStyle,
    WinXpStyle? listStyle,
    WinXpStyle? groupBoxStyle,
    WinXpStyle? tabStyle,
    WinXpStyle? menuStyle,
    WinXpStyle? scrollbarStyle,
    WinXpStyle? tableStyle,
    WinXpStyle? treeStyle,
    WinXpStyle? toolbarStyle,
    WinXpStyle? statusBarStyle,
    WinXpStyle? progressStyle,
    WinXpStyle? sliderStyle,
    WinXpStyle? windowStyle,
    WinXpStyle? tooltipStyle,
    WinXpStyle? sidebarStyle,
    WinXpStyle? sectionHeaderStyle,
    WinXpStyle? taskbarStyle,
    WinXpStyle? switchStyle,
    WinXpStyle? listTileStyle,
    WinXpStyle? cardStyle,
    WinXpStyle? calendarStyle,
    WinXpStyle? linkStyle,
    WinXpStyle? chipStyle,
    WinXpStyle? avatarStyle,
    WinXpStyle? bubbleStyle,
    WinXpStyle? toastStyle,
    WinXpStyle? skeletonStyle,
    WinXpStyle? statusViewStyle,
    WinXpStyle? chartStyle,
  }) {
    final base = _reference ?? this;
    return WinXpThemeData(
      colors: colors ?? base.colors,
      textTheme: textTheme ?? base.textTheme,
      pixelSize: pixelSize ?? base.pixelSize,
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
      toolbarStyle: toolbarStyle ?? base.toolbarStyle,
      statusBarStyle: statusBarStyle ?? base.statusBarStyle,
      progressStyle: progressStyle ?? base.progressStyle,
      sliderStyle: sliderStyle ?? base.sliderStyle,
      windowStyle: windowStyle ?? base.windowStyle,
      tooltipStyle: tooltipStyle ?? base.tooltipStyle,
      sidebarStyle: sidebarStyle ?? base.sidebarStyle,
      sectionHeaderStyle: sectionHeaderStyle ?? base.sectionHeaderStyle,
      taskbarStyle: taskbarStyle ?? base.taskbarStyle,
      switchStyle: switchStyle ?? base.switchStyle,
      listTileStyle: listTileStyle ?? base.listTileStyle,
      cardStyle: cardStyle ?? base.cardStyle,
      calendarStyle: calendarStyle ?? base.calendarStyle,
      linkStyle: linkStyle ?? base.linkStyle,
      chipStyle: chipStyle ?? base.chipStyle,
      avatarStyle: avatarStyle ?? base.avatarStyle,
      bubbleStyle: bubbleStyle ?? base.bubbleStyle,
      toastStyle: toastStyle ?? base.toastStyle,
      skeletonStyle: skeletonStyle ?? base.skeletonStyle,
      statusViewStyle: statusViewStyle ?? base.statusViewStyle,
      chartStyle: chartStyle ?? base.chartStyle,
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    pixelSize,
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
    toolbarStyle,
    statusBarStyle,
    progressStyle,
    sliderStyle,
    windowStyle,
    tooltipStyle,
    sidebarStyle,
    sectionHeaderStyle,
    taskbarStyle,
    switchStyle,
    listTileStyle,
    cardStyle,
    calendarStyle,
    linkStyle,
    chipStyle,
    avatarStyle,
    bubbleStyle,
    toastStyle,
    skeletonStyle,
    statusViewStyle,
    chartStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is WinXpThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WinXpColors>('colors', colors))
      ..add(DiagnosticsProperty<WinXpTextTheme>('textTheme', textTheme))
      ..add(DoubleProperty('pixelSize', pixelSize, defaultValue: 1.0))
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'checkboxStyle',
          checkboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'radioStyle',
          radioStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'textFieldStyle',
          textFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'numberFieldStyle',
          numberFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'selectStyle',
          selectStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'listStyle',
          listStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'groupBoxStyle',
          groupBoxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'tabStyle',
          tabStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'menuStyle',
          menuStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'scrollbarStyle',
          scrollbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'tableStyle',
          tableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'treeStyle',
          treeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'toolbarStyle',
          toolbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'statusBarStyle',
          statusBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'progressStyle',
          progressStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'sliderStyle',
          sliderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'windowStyle',
          windowStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'tooltipStyle',
          tooltipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'sidebarStyle',
          sidebarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'sectionHeaderStyle',
          sectionHeaderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'taskbarStyle',
          taskbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'switchStyle',
          switchStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'listTileStyle',
          listTileStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'cardStyle',
          cardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'calendarStyle',
          calendarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'linkStyle',
          linkStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'chipStyle',
          chipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'avatarStyle',
          avatarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'bubbleStyle',
          bubbleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'toastStyle',
          toastStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'statusViewStyle',
          statusViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>(
          'chartStyle',
          chartStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives the widgets below it a [WinXpThemeData], the grid for the screen, and
/// text on it in this package's typeface.
///
/// {@category Theme}
class WinXpTheme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const WinXpTheme({super.key, required this.data, required this.child});

  /// The theme.
  final WinXpThemeData data;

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
  static WinXpThemeData of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_WinXpThemeScope>();
    if (scope != null) return scope.resolved;
    final base = WinXpThemeData.light();
    return WinXpThemeData._resolved(
      base,
      base.textTheme.resolve(
        WinXpGrid.of(context),
        1,
        touched: isTouched(context),
      ),
    );
  }

  // How much larger or smaller the user has set the text.
  static double _textScaleOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_WinXpThemeScope>()?.scale ??
          1) *
      MediaQuery.textScalerOf(context).scale(20) /
      20;

  @override
  Widget build(BuildContext context) {
    final reference = data._reference ?? data;
    final media = MediaQuery.of(context);
    // A theme inside another keeps the outer one's scale.
    final scale = _textScaleOf(context);
    final grid = WinXpGrid(
      pixelSize: reference.pixelSize,
      devicePixelRatio: media.devicePixelRatio,
    );
    final targets = RawTapTargets.maybeOf(context);
    final touched = !(targets ?? tapTargets).sizeOn().isEmpty;
    final resolved = WinXpThemeData._resolved(
      reference,
      reference.textTheme.resolve(grid, scale, touched: touched),
    );
    final colors = reference.colors;
    final themed = _WinXpThemeScope(
      resolved: resolved,
      scale: scale,
      child: WinXpGridScope(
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
    properties.add(DiagnosticsProperty<WinXpThemeData>('data', data));
  }
}

class _WinXpThemeScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _WinXpThemeScope({
    required this.resolved,
    required this.scale,
    required super.child,
  });

  final WinXpThemeData resolved;

  // The text scale that the styles have.
  final double scale;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      WinXpTheme(data: resolved._reference ?? resolved, child: child);

  @override
  bool updateShouldNotify(_WinXpThemeScope oldWidget) =>
      oldWidget.resolved != resolved || oldWidget.scale != scale;
}
