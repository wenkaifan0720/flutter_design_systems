import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How one part looks: ui_core's [RawStyle] under the look's name, so every look's parts take one style, read the same
/// way. Every slot resolves for the part's states ([WidgetState.disabled], [WidgetState.hovered],
/// [WidgetState.focused], [WidgetState.pressed], [WidgetState.selected], [WidgetState.error]).
///
/// A part reads each slot from its own `style:` first, then from its component theme on `RetroDesktopThemeData`, then
/// from the theme-wide settings (`appearance`'s outlines, `density`, `typeface`), then from the look's own default. A
/// slot that is null, or resolves to null for the states at hand, falls through to the next.
///
/// | slot | what it sets |
/// |---|---|
/// | `fill` | the surface or plate |
/// | `foreground` | the text and icons on it |
/// | `edge` | the edge's colour, at the look's width |
/// | `overlay` | an overlay over the surface in the states it resolves for (the period drew none on hover) |
/// | `side` | the whole edge, colour and width; it wins over `edge` (the look's widths are 1 and 2) |
/// | `shape` | the outline: by default the appearance's at the part's step (`RetroDesktopShapes`) |
/// | `padding` | the space between the edge and what stands inside |
/// | `minimumSize` | the least the surface stands; the tap target stays the minimum touch target (`RawTapTargets`, 40) on touch, the desk's 40 high elsewhere |
/// | `textStyle` | the text's style, merged over the look's (its colour comes from `foreground`) |
/// | `iconSize` | an icon's size |
///
/// `merge` keeps a slot whole, as `ButtonStyle.merge` does; [RawStyle.layered] falls through within a slot, state by
/// state.
///
/// The look's bounds: a `shape` is held to the period's outlines on the pixel grid (`RetroDesktopShapes.onGrid`): a
/// `RetroDesktopBorder`, a circle, or a round of up to 8 on whole pixels where the appearance rounds (square in
/// Chisel); a stadium, a superellipse or a larger radius keeps the part's own outline, and a shape's edge is at most 2
/// wide. A soft shadow or a hover overlay leaves the look too. Colours are free where the look has one: a surface, its text,
/// the highlight.
///
/// ```dart
/// RetroDesktopStyle(backgroundColor: WidgetStatePropertyAll(Color(0xFFE0E0E0)))
/// ```
typedef RetroDesktopStyle = RawStyle;

/// A part's style layers (its `style:`, then its component theme) read at its states: ui_core's [RawStyleOf].
///
/// ```dart
/// RetroDesktopStyleOf([style, theme.buttonTheme], states).fill
/// ```
typedef RetroDesktopStyleOf = RawStyleOf;

/// The look's own layering of a component theme over its default for a part.
extension RetroDesktopStyleLayers on RawStyle {
  /// This over [below], slot by slot and state by state: a slot of this that is absent, or resolves to null for the
  /// states at hand, takes [below]'s ([RawStyle.layered]).
  RawStyle over(RawStyle? below) => RawStyle.layered([this, below]);
}

/// Every component theme in one, as `ThemeData` holds Material's: what `RetroDesktopThemeData` carries and lerps.
@immutable
class RetroDesktopComponentThemes with Diagnosticable {
  /// All empty: the look's own throughout.
  const RetroDesktopComponentThemes({
    this.defaultButton = const RetroDesktopStyle(),
    this.button = const RetroDesktopStyle(),
    this.textButton = const RetroDesktopStyle(),
    this.iconButton = const RetroDesktopStyle(),
    this.checkbox = const RetroDesktopStyle(),
    this.radio = const RetroDesktopStyle(),
    this.switchTheme = const RetroDesktopStyle(),
    this.textField = const RetroDesktopStyle(),
    this.chip = const RetroDesktopStyle(),
    this.slider = const RetroDesktopStyle(),
    this.segmentedButton = const RetroDesktopStyle(),
    this.card = const RetroDesktopStyle(),
    this.dialog = const RetroDesktopStyle(),
    this.sheet = const RetroDesktopStyle(),
    this.menu = const RetroDesktopStyle(),
    this.snackBar = const RetroDesktopStyle(),
    this.tooltip = const RetroDesktopStyle(),
    this.badge = const RetroDesktopStyle(),
    this.avatar = const RetroDesktopStyle(),
    this.option = const RetroDesktopStyle(),
    this.stepper = const RetroDesktopStyle(),
    this.datePicker = const RetroDesktopStyle(),
    this.timePicker = const RetroDesktopStyle(),
    this.appBar = const RetroDesktopStyle(),
    this.navigationBar = const RetroDesktopStyle(),
    this.tabBar = const RetroDesktopStyle(),
    this.listTile = const RetroDesktopStyle(),
    this.disclosure = const RetroDesktopStyle(),
    this.progress = const RetroDesktopStyle(),
    this.notice = const RetroDesktopStyle(),
    this.divider = const RetroDesktopStyle(),
    this.chart = const RetroDesktopStyle(),
    this.toolbar = const RetroDesktopStyle(),
    this.tag = const RetroDesktopStyle(),
    this.breadcrumb = const RetroDesktopStyle(),
    this.table = const RetroDesktopStyle(),
    this.tree = const RetroDesktopStyle(),
    this.timeline = const RetroDesktopStyle(),
    this.calendar = const RetroDesktopStyle(),
    this.popover = const RetroDesktopStyle(),
    this.menuBar = const RetroDesktopStyle(),
    this.scrollTrack = const RetroDesktopStyle(),
    this.scrollThumb = const RetroDesktopStyle(),
    this.scrollArrow = const RetroDesktopStyle(),
    this.status = const RetroDesktopStyle(),
    this.groupBox = const RetroDesktopStyle(),
    this.windowShade = const RetroDesktopStyle(),
    this.rating = const RetroDesktopStyle(),
    this.pagination = const RetroDesktopStyle(),
    this.colorPicker = const RetroDesktopStyle(),
    this.desktop = const RetroDesktopStyle(),
    this.well = const RetroDesktopStyle(),
    this.window = const RetroDesktopStyle(),
  });

  /// The act button's.
  final RetroDesktopStyle defaultButton;

  /// The line button's.
  final RetroDesktopStyle button;

  /// The quiet button's.
  final RetroDesktopStyle textButton;

  /// The icon button's.
  final RetroDesktopStyle iconButton;

  /// A tick box's.
  final RetroDesktopStyle checkbox;

  /// The radio's.
  final RetroDesktopStyle radio;

  /// The switch's.
  final RetroDesktopStyle switchTheme;

  /// A field's.
  final RetroDesktopStyle textField;

  /// A chip's.
  final RetroDesktopStyle chip;

  /// The slider's.
  final RetroDesktopStyle slider;

  /// The segmented strip's.
  final RetroDesktopStyle segmentedButton;

  /// A card's.
  final RetroDesktopStyle card;

  /// A dialog's.
  final RetroDesktopStyle dialog;

  /// A bottom sheet's.
  final RetroDesktopStyle sheet;

  /// A menu's.
  final RetroDesktopStyle menu;

  /// The snack bar's.
  final RetroDesktopStyle snackBar;

  /// The tooltip's.
  final RetroDesktopStyle tooltip;

  /// The badge's.
  final RetroDesktopStyle badge;

  /// The avatar's.
  final RetroDesktopStyle avatar;

  /// An option's, and a time slot's.
  final RetroDesktopStyle option;

  /// The number stepper's.
  final RetroDesktopStyle stepper;

  /// The date picker's.
  final RetroDesktopStyle datePicker;

  /// The time picker's.
  final RetroDesktopStyle timePicker;

  /// The appBar appearance.
  final RetroDesktopStyle appBar;

  /// The navigationBar appearance.
  final RetroDesktopStyle navigationBar;

  /// The tabBar appearance.
  final RetroDesktopStyle tabBar;

  /// The listTile appearance.
  final RetroDesktopStyle listTile;

  /// The disclosure appearance.
  final RetroDesktopStyle disclosure;

  /// The progress appearance.
  final RetroDesktopStyle progress;

  /// The notice appearance.
  final RetroDesktopStyle notice;

  /// The divider appearance.
  final RetroDesktopStyle divider;

  /// The chart appearance.
  final RetroDesktopStyle chart;

  /// The window appearance.
  final RetroDesktopStyle window;

  /// The well appearance.
  final RetroDesktopStyle well;

  /// The toolbar appearance.
  final RetroDesktopStyle toolbar;

  /// A tag's and a flag's appearance.
  final RetroDesktopStyle tag;

  /// A breadcrumb's appearance.
  final RetroDesktopStyle breadcrumb;

  /// A table's, a data table's and a static one's appearance.
  final RetroDesktopStyle table;

  /// A tree view's appearance.
  final RetroDesktopStyle tree;

  /// A timeline's appearance.
  final RetroDesktopStyle timeline;

  /// A calendar's and a date range picker's appearance.
  final RetroDesktopStyle calendar;

  /// A popover's appearance.
  final RetroDesktopStyle popover;

  /// A menu bar's appearance.
  final RetroDesktopStyle menuBar;

  /// A scroll area's track appearance.
  final RetroDesktopStyle scrollTrack;

  /// A scroll area's thumb appearance.
  final RetroDesktopStyle scrollThumb;

  /// A scroll area's arrow buttons appearance.
  final RetroDesktopStyle scrollArrow;

  /// The states' (empty, loading, success, error, status view) appearance.
  final RetroDesktopStyle status;

  /// A group box's appearance.
  final RetroDesktopStyle groupBox;

  /// A window shade's appearance.
  final RetroDesktopStyle windowShade;

  /// A rating's appearance.
  final RetroDesktopStyle rating;

  /// A pagination's appearance.
  final RetroDesktopStyle pagination;

  /// A colour picker's appearance.
  final RetroDesktopStyle colorPicker;

  /// The desktop's background appearance.
  final RetroDesktopStyle desktop;

  static const List<String> _names = [
    'defaultButton',
    'button',
    'textButton',
    'iconButton',
    'checkbox',
    'radio',
    'switchTheme',
    'textField',
    'chip',
    'slider',
    'segmentedButton',
    'card',
    'dialog',
    'sheet',
    'menu',
    'snackBar',
    'tooltip',
    'badge',
    'avatar',
    'option',
    'stepper',
    'datePicker',
    'timePicker',
    'appBar',
    'navigationBar',
    'tabBar',
    'listTile',
    'disclosure',
    'progress',
    'notice',
    'divider',
    'chart',
    'toolbar',
    'well',
    'window',
    'tag',
    'breadcrumb',
    'table',
    'tree',
    'timeline',
    'calendar',
    'popover',
    'menuBar',
    'scrollTrack',
    'scrollThumb',
    'scrollArrow',
    'status',
    'groupBox',
    'windowShade',
    'rating',
    'pagination',
    'colorPicker',
    'desktop',
  ];

  List<RetroDesktopStyle> get _all => [
    defaultButton,
    button,
    textButton,
    iconButton,
    checkbox,
    radio,
    switchTheme,
    textField,
    chip,
    slider,
    segmentedButton,
    card,
    dialog,
    sheet,
    menu,
    snackBar,
    tooltip,
    badge,
    avatar,
    option,
    stepper,
    datePicker,
    timePicker,
    appBar,
    navigationBar,
    tabBar,
    listTile,
    disclosure,
    progress,
    notice,
    divider,
    chart,
    toolbar,
    well,
    window,
    tag,
    breadcrumb,
    table,
    tree,
    timeline,
    calendar,
    popover,
    menuBar,
    scrollTrack,
    scrollThumb,
    scrollArrow,
    status,
    groupBox,
    windowShade,
    rating,
    pagination,
    colorPicker,
    desktop,
  ];

  static RetroDesktopComponentThemes _of(List<RetroDesktopStyle> s) =>
      RetroDesktopComponentThemes(
        defaultButton: s[0],
        button: s[1],
        textButton: s[2],
        iconButton: s[3],
        checkbox: s[4],
        radio: s[5],
        switchTheme: s[6],
        textField: s[7],
        chip: s[8],
        slider: s[9],
        segmentedButton: s[10],
        card: s[11],
        dialog: s[12],
        sheet: s[13],
        menu: s[14],
        snackBar: s[15],
        tooltip: s[16],
        badge: s[17],
        avatar: s[18],
        option: s[19],
        stepper: s[20],
        datePicker: s[21],
        timePicker: s[22],
        appBar: s[23],
        navigationBar: s[24],
        tabBar: s[25],
        listTile: s[26],
        disclosure: s[27],
        progress: s[28],
        notice: s[29],
        divider: s[30],
        chart: s[31],
        window: s[34],
        well: s[33],
        toolbar: s[32],
        tag: s[35],
        breadcrumb: s[36],
        table: s[37],
        tree: s[38],
        timeline: s[39],
        calendar: s[40],
        popover: s[41],
        menuBar: s[42],
        scrollTrack: s[43],
        scrollThumb: s[44],
        scrollArrow: s[45],
        status: s[46],
        groupBox: s[47],
        windowShade: s[48],
        rating: s[49],
        pagination: s[50],
        colorPicker: s[51],
        desktop: s[52],
      );

  /// This with the named themes changed.
  RetroDesktopComponentThemes copyWith({
    RetroDesktopStyle? defaultButton,
    RetroDesktopStyle? button,
    RetroDesktopStyle? textButton,
    RetroDesktopStyle? iconButton,
    RetroDesktopStyle? checkbox,
    RetroDesktopStyle? radio,
    RetroDesktopStyle? switchTheme,
    RetroDesktopStyle? textField,
    RetroDesktopStyle? chip,
    RetroDesktopStyle? slider,
    RetroDesktopStyle? segmentedButton,
    RetroDesktopStyle? card,
    RetroDesktopStyle? dialog,
    RetroDesktopStyle? sheet,
    RetroDesktopStyle? menu,
    RetroDesktopStyle? snackBar,
    RetroDesktopStyle? tooltip,
    RetroDesktopStyle? badge,
    RetroDesktopStyle? avatar,
    RetroDesktopStyle? option,
    RetroDesktopStyle? stepper,
    RetroDesktopStyle? datePicker,
    RetroDesktopStyle? timePicker,
    RetroDesktopStyle? appBar,
    RetroDesktopStyle? navigationBar,
    RetroDesktopStyle? tabBar,
    RetroDesktopStyle? listTile,
    RetroDesktopStyle? disclosure,
    RetroDesktopStyle? progress,
    RetroDesktopStyle? notice,
    RetroDesktopStyle? divider,
    RetroDesktopStyle? chart,
    RetroDesktopStyle? toolbar,
    RetroDesktopStyle? well,
    RetroDesktopStyle? window,
    RetroDesktopStyle? tag,
    RetroDesktopStyle? breadcrumb,
    RetroDesktopStyle? table,
    RetroDesktopStyle? tree,
    RetroDesktopStyle? timeline,
    RetroDesktopStyle? calendar,
    RetroDesktopStyle? popover,
    RetroDesktopStyle? menuBar,
    RetroDesktopStyle? scrollTrack,
    RetroDesktopStyle? scrollThumb,
    RetroDesktopStyle? scrollArrow,
    RetroDesktopStyle? status,
    RetroDesktopStyle? groupBox,
    RetroDesktopStyle? windowShade,
    RetroDesktopStyle? rating,
    RetroDesktopStyle? pagination,
    RetroDesktopStyle? colorPicker,
    RetroDesktopStyle? desktop,
  }) => RetroDesktopComponentThemes(
    defaultButton: defaultButton ?? this.defaultButton,
    button: button ?? this.button,
    textButton: textButton ?? this.textButton,
    iconButton: iconButton ?? this.iconButton,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    textField: textField ?? this.textField,
    chip: chip ?? this.chip,
    slider: slider ?? this.slider,
    segmentedButton: segmentedButton ?? this.segmentedButton,
    card: card ?? this.card,
    dialog: dialog ?? this.dialog,
    sheet: sheet ?? this.sheet,
    menu: menu ?? this.menu,
    snackBar: snackBar ?? this.snackBar,
    tooltip: tooltip ?? this.tooltip,
    badge: badge ?? this.badge,
    avatar: avatar ?? this.avatar,
    option: option ?? this.option,
    stepper: stepper ?? this.stepper,
    datePicker: datePicker ?? this.datePicker,
    timePicker: timePicker ?? this.timePicker,
    appBar: appBar ?? this.appBar,
    navigationBar: navigationBar ?? this.navigationBar,
    tabBar: tabBar ?? this.tabBar,
    listTile: listTile ?? this.listTile,
    disclosure: disclosure ?? this.disclosure,
    progress: progress ?? this.progress,
    notice: notice ?? this.notice,
    divider: divider ?? this.divider,
    chart: chart ?? this.chart,
    toolbar: toolbar ?? this.toolbar,
    well: well ?? this.well,
    window: window ?? this.window,
    tag: tag ?? this.tag,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    table: table ?? this.table,
    tree: tree ?? this.tree,
    timeline: timeline ?? this.timeline,
    calendar: calendar ?? this.calendar,
    popover: popover ?? this.popover,
    menuBar: menuBar ?? this.menuBar,
    scrollTrack: scrollTrack ?? this.scrollTrack,
    scrollThumb: scrollThumb ?? this.scrollThumb,
    scrollArrow: scrollArrow ?? this.scrollArrow,
    status: status ?? this.status,
    groupBox: groupBox ?? this.groupBox,
    windowShade: windowShade ?? this.windowShade,
    rating: rating ?? this.rating,
    pagination: pagination ?? this.pagination,
    colorPicker: colorPicker ?? this.colorPicker,
    desktop: desktop ?? this.desktop,
  );

  /// Between [a] and [b], theme by theme.
  static RetroDesktopComponentThemes lerp(
    RetroDesktopComponentThemes a,
    RetroDesktopComponentThemes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._all, y = b._all;
    return _of([
      for (var i = 0; i < x.length; i++) RetroDesktopStyle.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetroDesktopComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < _names.length; i++) {
      properties.add(
        DiagnosticsProperty<RetroDesktopStyle>(
          _names[i],
          all[i],
          defaultValue: const RetroDesktopStyle(),
        ),
      );
    }
  }
}

/// The states a painted control is in, for its style.
Set<WidgetState> retroDesktopStates({
  bool enabled = true,
  bool hovered = false,
  bool focused = false,
  bool pressed = false,
  bool selected = false,
  bool error = false,
}) => {
  if (!enabled) WidgetState.disabled,
  if (hovered) WidgetState.hovered,
  if (focused) WidgetState.focused,
  if (pressed) WidgetState.pressed,
  if (selected) WidgetState.selected,
  if (error) WidgetState.error,
};
