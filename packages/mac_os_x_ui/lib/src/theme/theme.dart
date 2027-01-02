import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'style.dart';
import 'text_theme.dart';

/// The theme: the colours, the text styles, and a style for each kind of
/// component.
///
/// ```dart
/// MacOsXTheme(
///   data: MacOsXThemeData(
///     buttonStyle: const MacOsXStyle(
///       minimumSize: WidgetStatePropertyAll(Size(90, 21)),
///     ),
///   ),
///   child: const Settings(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class MacOsXThemeData with Diagnosticable {
  /// A theme with the given values; what is null is this package's own.
  const MacOsXThemeData({
    this.colors = const MacOsXColors.light(),
    this._textTheme,
    this.buttonStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.menuStyle,
    this.tabsStyle,
    this.sliderStyle,
    this.listStyle,
    this.scrollbarStyle,
    this.windowStyle,
    this.toolbarStyle,
    this.segmentedStyle,
    this.iconButtonStyle,
    this.disclosureStyle,
    this.tooltipStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.cardStyle,
    this.listTileStyle,
    this.sectionHeaderStyle,
    this.chipStyle,
    this.switchStyle,
    this.avatarStyle,
    this.toastStyle,
    this.bottomSheetStyle,
    this.calendarStyle,
    this.bubbleStyle,
    this.skeletonStyle,
    this.statusViewStyle,
    this.chartStyle,
    this.linkStyle,
  });

  /// This package's own theme in light mode.
  const MacOsXThemeData.light() : this();

  /// This package's own theme in dark mode.
  const MacOsXThemeData.dark() : this(colors: const MacOsXColors.dark());

  /// The colours.
  final MacOsXColors colors;

  /// The text styles. [MacOsXTheme.of] gives this package's own ones in the size
  /// for a mouse or for a finger.
  MacOsXTextTheme get textTheme => _textTheme ?? MacOsXTextTheme.standard();
  final MacOsXTextTheme? _textTheme;

  /// The style of every [MacOsXButton].
  final MacOsXStyle? buttonStyle;

  /// The style of every [MacOsXCheckbox].
  final MacOsXStyle? checkboxStyle;

  /// The style of every [MacOsXRadio].
  final MacOsXStyle? radioStyle;

  /// The style of every [MacOsXTextField]. The number field uses it too.
  final MacOsXStyle? textFieldStyle;

  /// The style of every [MacOsXSelect].
  final MacOsXStyle? selectStyle;

  /// The style of every menu: a [MacOsXMenuBar]'s, a [MacOsXContextMenu]'s,
  /// a [MacOsXMenu]'s and a [MacOsXSelect]'s.
  final MacOsXStyle? menuStyle;

  /// The style of every [MacOsXTabs].
  final MacOsXStyle? tabsStyle;

  /// The style of every [MacOsXSlider].
  final MacOsXStyle? sliderStyle;

  /// The style of every [MacOsXList] and [MacOsXTable].
  final MacOsXStyle? listStyle;

  /// The style of every [MacOsXScrollbar].
  final MacOsXStyle? scrollbarStyle;

  /// The style of every [MacOsXWindow].
  final MacOsXStyle? windowStyle;

  /// The style of every [MacOsXToolbar].
  final MacOsXStyle? toolbarStyle;

  /// The style of every [MacOsXSegmentedControl].
  final MacOsXStyle? segmentedStyle;

  /// The style of every [MacOsXIconButton].
  final MacOsXStyle? iconButtonStyle;

  /// The style of every [MacOsXDisclosure].
  final MacOsXStyle? disclosureStyle;

  /// The style of every [MacOsXTooltip].
  final MacOsXStyle? tooltipStyle;

  /// The style of every [MacOsXAppBar].
  final MacOsXStyle? appBarStyle;

  /// The style of every [MacOsXNavigationBar].
  final MacOsXStyle? navigationStyle;

  /// The style of every [MacOsXCard].
  final MacOsXStyle? cardStyle;

  /// The style of every [MacOsXListTile].
  final MacOsXStyle? listTileStyle;

  /// The style of every [MacOsXSectionHeader].
  final MacOsXStyle? sectionHeaderStyle;

  /// The style of every [MacOsXChip].
  final MacOsXStyle? chipStyle;

  /// The style of every [MacOsXSwitch].
  final MacOsXStyle? switchStyle;

  /// The style of every [MacOsXAvatar].
  final MacOsXStyle? avatarStyle;

  /// The style of the messages of [showMacOsXToast].
  final MacOsXStyle? toastStyle;

  /// The style of every sheet of [showMacOsXBottomSheet].
  final MacOsXStyle? bottomSheetStyle;

  /// The style of every [MacOsXCalendar].
  final MacOsXStyle? calendarStyle;

  /// The style of every [MacOsXChatBubble].
  final MacOsXStyle? bubbleStyle;

  /// The style of every [MacOsXSkeleton].
  final MacOsXStyle? skeletonStyle;

  /// The style of every [MacOsXStatusView].
  final MacOsXStyle? statusViewStyle;

  /// The style of every [MacOsXBarChart].
  final MacOsXStyle? chartStyle;

  /// The style of every [MacOsXLink].
  final MacOsXStyle? linkStyle;

  /// A copy with the given values replaced.
  MacOsXThemeData copyWith({
    MacOsXColors? colors,
    MacOsXTextTheme? textTheme,
    MacOsXStyle? buttonStyle,
    MacOsXStyle? checkboxStyle,
    MacOsXStyle? radioStyle,
    MacOsXStyle? textFieldStyle,
    MacOsXStyle? selectStyle,
    MacOsXStyle? menuStyle,
    MacOsXStyle? tabsStyle,
    MacOsXStyle? sliderStyle,
    MacOsXStyle? listStyle,
    MacOsXStyle? scrollbarStyle,
    MacOsXStyle? windowStyle,
    MacOsXStyle? toolbarStyle,
    MacOsXStyle? segmentedStyle,
    MacOsXStyle? iconButtonStyle,
    MacOsXStyle? disclosureStyle,
    MacOsXStyle? tooltipStyle,
    MacOsXStyle? appBarStyle,
    MacOsXStyle? navigationStyle,
    MacOsXStyle? cardStyle,
    MacOsXStyle? listTileStyle,
    MacOsXStyle? sectionHeaderStyle,
    MacOsXStyle? chipStyle,
    MacOsXStyle? switchStyle,
    MacOsXStyle? avatarStyle,
    MacOsXStyle? toastStyle,
    MacOsXStyle? bottomSheetStyle,
    MacOsXStyle? calendarStyle,
    MacOsXStyle? bubbleStyle,
    MacOsXStyle? skeletonStyle,
    MacOsXStyle? statusViewStyle,
    MacOsXStyle? chartStyle,
    MacOsXStyle? linkStyle,
  }) => MacOsXThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? _textTheme,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    tabsStyle: tabsStyle ?? this.tabsStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    listStyle: listStyle ?? this.listStyle,
    scrollbarStyle: scrollbarStyle ?? this.scrollbarStyle,
    windowStyle: windowStyle ?? this.windowStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    bottomSheetStyle: bottomSheetStyle ?? this.bottomSheetStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    bubbleStyle: bubbleStyle ?? this.bubbleStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    linkStyle: linkStyle ?? this.linkStyle,
  );

  List<Object?> get _all => [
    colors,
    _textTheme,
    buttonStyle,
    checkboxStyle,
    radioStyle,
    textFieldStyle,
    selectStyle,
    menuStyle,
    tabsStyle,
    sliderStyle,
    listStyle,
    scrollbarStyle,
    windowStyle,
    toolbarStyle,
    segmentedStyle,
    iconButtonStyle,
    disclosureStyle,
    tooltipStyle,
    appBarStyle,
    navigationStyle,
    cardStyle,
    listTileStyle,
    sectionHeaderStyle,
    chipStyle,
    switchStyle,
    avatarStyle,
    toastStyle,
    bottomSheetStyle,
    calendarStyle,
    bubbleStyle,
    skeletonStyle,
    statusViewStyle,
    chartStyle,
    linkStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is MacOsXThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<MacOsXColors>('colors', colors))
      ..add(DiagnosticsProperty<MacOsXTextTheme>('textTheme', textTheme))
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'checkboxStyle',
          checkboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'radioStyle',
          radioStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'textFieldStyle',
          textFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'selectStyle',
          selectStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'menuStyle',
          menuStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'tabsStyle',
          tabsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'sliderStyle',
          sliderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'listStyle',
          listStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'scrollbarStyle',
          scrollbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'windowStyle',
          windowStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'toolbarStyle',
          toolbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'segmentedStyle',
          segmentedStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'iconButtonStyle',
          iconButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'disclosureStyle',
          disclosureStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'tooltipStyle',
          tooltipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'appBarStyle',
          appBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'navigationStyle',
          navigationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'cardStyle',
          cardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'listTileStyle',
          listTileStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'sectionHeaderStyle',
          sectionHeaderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'chipStyle',
          chipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'switchStyle',
          switchStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'avatarStyle',
          avatarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'toastStyle',
          toastStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'bottomSheetStyle',
          bottomSheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'calendarStyle',
          calendarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'bubbleStyle',
          bubbleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'statusViewStyle',
          statusViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'chartStyle',
          chartStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>(
          'linkStyle',
          linkStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives the widgets below it a [MacOsXThemeData], and text in this package's
/// typeface.
///
/// {@category Theme}
class MacOsXTheme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const MacOsXTheme({super.key, required this.data, required this.child});

  /// The theme.
  final MacOsXThemeData data;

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
  static MacOsXThemeData of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_MacOsXThemeScope>()
          ?.resolved ??
      const MacOsXThemeData.light();

  @override
  Widget build(BuildContext context) {
    final targets = RawTapTargets.maybeOf(context);
    final resolved = data._textTheme == null
        ? data.copyWith(
            textTheme: MacOsXTextTheme.standard(
              touched: !(targets ?? tapTargets).sizeOn().isEmpty,
            ),
          )
        : data;
    final themed = _MacOsXThemeScope(
      data: data,
      resolved: resolved,
      child: DefaultTextStyle(
        style: resolved.textTheme.body.copyWith(color: data.colors.text),
        child: child,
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
    properties.add(DiagnosticsProperty<MacOsXThemeData>('data', data));
  }
}

class _MacOsXThemeScope extends InheritedTheme {
  const _MacOsXThemeScope({
    required this.data,
    required this.resolved,
    required super.child,
  });

  final MacOsXThemeData data;
  final MacOsXThemeData resolved;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      MacOsXTheme(data: data, child: child);

  @override
  bool updateShouldNotify(_MacOsXThemeScope oldWidget) =>
      oldWidget.resolved != resolved || oldWidget.data != data;
}
