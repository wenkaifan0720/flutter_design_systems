// How a part looks, slot by slot, and the component themes that carry one
// per part: what `Fluent2ThemeData` holds and lerps, as Material's
// `ThemeData` holds its component themes.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf;

/// How one part looks, as Material's `ButtonStyle` is: every slot resolves for the part's states
/// ([WidgetState.disabled], [WidgetState.hovered], [WidgetState.focused], [WidgetState.pressed],
/// [WidgetState.selected], [WidgetState.error]).
///
/// A part reads each slot from its own `style:` first, then from its component theme on `Fluent2ThemeData`, then
/// from Fluent's own (moved by the theme's `density`). A slot
/// that is null, or resolves to null for the states at hand, falls through to the next.
///
/// | slot | what it sets |
/// |---|---|
/// | [fill] | the surface or plate |
/// | [foreground] | the text and icons on it |
/// | [edge] | the border's colour, at Fluent's width |
/// | [overlay] | the overlay on the surface while hovered, focused or pressed |
/// | [side] | the whole border, colour and width; it wins over [edge] |
/// | [shape] | the outline: a Flutter border on the corner scale, or any [OutlinedBorder] |
/// | [padding] | the space between the border and what stands inside |
/// | [minimumSize] | the least the surface stands; the tap target stays the base: Fluent's 24 under a finger and a pointer unless an app raises it |
/// | [textStyle] | the text's style, merged over Fluent's (its colour comes from [foreground]) |
/// | [iconSize] | an icon's size |
///
/// Each part's doc says which slots it reads. Its shape animates when a state changes it, as a Material 3 button's
/// does. It is ui_core's [RawStyle], so every look's parts take the same
/// style, read the same way: build one as `Fluent2Style(...)` or
/// `RawStyle(...)`.
///
/// ```dart
/// Fluent2Button(
///   onPressed: () {},
///   style: Fluent2Style(
///     shape: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.pressed)
///           ? const StadiumBorder()
///           : const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
///     ),
///     padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
///   ),
///   child: const Text('Send'),
/// )
/// ```
typedef Fluent2Style = RawStyle;

/// Every component theme in one, as `ThemeData` holds Material's: what
/// `Fluent2ThemeData` carries and lerps. Each is empty by default: the part
/// draws Fluent's own.
@immutable
class Fluent2ComponentThemes with Diagnosticable {
  /// All empty: Fluent's own throughout.
  const Fluent2ComponentThemes({
    this.primaryButton = const Fluent2Style(),
    this.secondaryButton = const Fluent2Style(),
    this.outlineButton = const Fluent2Style(),
    this.subtleButton = const Fluent2Style(),
    this.transparentButton = const Fluent2Style(),
    this.iconButton = const Fluent2Style(),
    this.checkbox = const Fluent2Style(),
    this.radio = const Fluent2Style(),
    this.switchTheme = const Fluent2Style(),
    this.textField = const Fluent2Style(),
    this.tag = const Fluent2Style(),
    this.slider = const Fluent2Style(),
    this.segmentedButton = const Fluent2Style(),
    this.tabList = const Fluent2Style(),
    this.card = const Fluent2Style(),
    this.listItem = const Fluent2Style(),
    this.dialog = const Fluent2Style(),
    this.bottomSheet = const Fluent2Style(),
    this.menu = const Fluent2Style(),
    this.toast = const Fluent2Style(),
    this.tooltip = const Fluent2Style(),
    this.badge = const Fluent2Style(),
    this.avatar = const Fluent2Style(),
    this.navigationBar = const Fluent2Style(),
    this.navigationDrawer = const Fluent2Style(),
    this.navigationRail = const Fluent2Style(),
    this.appBar = const Fluent2Style(),
    this.messageBar = const Fluent2Style(),
    this.dataGrid = const Fluent2Style(),
    this.table = const Fluent2Style(),
    this.progressBar = const Fluent2Style(),
    this.spinner = const Fluent2Style(),
    this.breadcrumb = const Fluent2Style(),
    this.pagination = const Fluent2Style(),
    this.listGroup = const Fluent2Style(),
    this.accordion = const Fluent2Style(),
    this.popover = const Fluent2Style(),
    this.teachingPopover = const Fluent2Style(),
    this.toolbar = const Fluent2Style(),
    this.calendar = const Fluent2Style(),
    this.pickers = const Fluent2Style(),
    this.tree = const Fluent2Style(),
    this.persona = const Fluent2Style(),
    this.presenceBadge = const Fluent2Style(),
    this.skeleton = const Fluent2Style(),
    this.rating = const Fluent2Style(),
    this.image = const Fluent2Style(),
    this.label = const Fluent2Style(),
    this.divider = const Fluent2Style(),
    this.carousel = const Fluent2Style(),
    this.swipeActions = const Fluent2Style(),
    this.fab = const Fluent2Style(),
    this.actionSheet = const Fluent2Style(),
    this.statusView = const Fluent2Style(),
    this.charts = const Fluent2Style(),
    this.kbd = const Fluent2Style(),
    this.stat = const Fluent2Style(),
    this.iconTile = const Fluent2Style(),
    this.formField = const Fluent2Style(),
    this.header = const Fluent2Style(),
    this.signIn = const Fluent2Style(),
  });

  /// A primary button's: the brand fill, the one act of a surface.
  final Fluent2Style primaryButton;

  /// A secondary button's, the default appearance: the neutral fill in its stroke.
  final Fluent2Style secondaryButton;

  /// An outline button's: the stroke on the background.
  final Fluent2Style outlineButton;

  /// A subtle button's: no fill until hovered.
  final Fluent2Style subtleButton;

  /// A transparent button's: no fill in any state, brand words while hovered.
  final Fluent2Style transparentButton;

  /// An icon button's, read before its appearance's button theme.
  final Fluent2Style iconButton;

  /// A check box's.
  final Fluent2Style checkbox;

  /// A radio's.
  final Fluent2Style radio;

  /// A switch's.
  final Fluent2Style switchTheme;

  /// A field's frame: the text field, text area, search field, select, combobox, number field and the date picker's field.
  final Fluent2Style textField;

  /// A tag's and an interaction tag's.
  final Fluent2Style tag;

  /// A slider's.
  final Fluent2Style slider;

  /// The segmented strip's.
  final Fluent2Style segmentedButton;

  /// A tab bar's tabs.
  final Fluent2Style tabList;

  /// A card's.
  final Fluent2Style card;

  /// A list row's.
  final Fluent2Style listItem;

  /// A dialog's.
  final Fluent2Style dialog;

  /// A bottom sheet's.
  final Fluent2Style bottomSheet;

  /// A menu's and a popover's surface.
  final Fluent2Style menu;

  /// A toast's.
  final Fluent2Style toast;

  /// A tooltip's.
  final Fluent2Style tooltip;

  /// A badge's.
  final Fluent2Style badge;

  /// An avatar's.
  final Fluent2Style avatar;

  /// A phone tab bar's.
  final Fluent2Style navigationBar;

  /// The nav pane's and its items'.
  final Fluent2Style navigationDrawer;

  /// A navigation rail's.
  final Fluent2Style navigationRail;

  /// A top bar's and its back button's.
  final Fluent2Style appBar;

  /// A message bar's.
  final Fluent2Style messageBar;

  /// A data grid's.
  final Fluent2Style dataGrid;

  /// A table's and a description list's.
  final Fluent2Style table;

  /// A progress bar's, a segment bar's and a step progress'.
  final Fluent2Style progressBar;

  /// A spinner's.
  final Fluent2Style spinner;

  /// A breadcrumb's.
  final Fluent2Style breadcrumb;

  /// A pagination's and page dots'.
  final Fluent2Style pagination;

  /// A list group's, a list section's, a section header's and a timeline's.
  final Fluent2Style listGroup;

  /// An accordion's.
  final Fluent2Style accordion;

  /// A popover's and a flyout's.
  final Fluent2Style popover;

  /// A teaching popover's.
  final Fluent2Style teachingPopover;

  /// A toolbar's, its groups' and a bottom action bar's.
  final Fluent2Style toolbar;

  /// A calendar's, a week strip's and a date block's.
  final Fluent2Style calendar;

  /// The pickers': time, date range, wheel, colour and file upload.
  final Fluent2Style pickers;

  /// A tree's.
  final Fluent2Style tree;

  /// A persona's and an avatar group's.
  final Fluent2Style persona;

  /// A presence badge's.
  final Fluent2Style presenceBadge;

  /// A skeleton's.
  final Fluent2Style skeleton;

  /// A rating's.
  final Fluent2Style rating;

  /// An image's, a grid tile's and a media grid's.
  final Fluent2Style image;

  /// A label's and an info label's.
  final Fluent2Style label;

  /// A divider's.
  final Fluent2Style divider;

  /// A carousel's.
  final Fluent2Style carousel;

  /// A swipe row's.
  final Fluent2Style swipeActions;

  /// A floating action button's.
  final Fluent2Style fab;

  /// An action sheet's.
  final Fluent2Style actionSheet;

  /// A status view's: empty, error and loading.
  final Fluent2Style statusView;

  /// The charts': sparkline, bar, line, area and pie.
  final Fluent2Style charts;

  /// A key's (Kbd).
  final Fluent2Style kbd;

  /// A stat's and a meta line's.
  final Fluent2Style stat;

  /// An icon tile's.
  final Fluent2Style iconTile;

  /// A form field's and a form section's.
  final Fluent2Style formField;

  /// A page header's, a detail header's and a hero's.
  final Fluent2Style header;

  /// A sign-in button's and stack's.
  final Fluent2Style signIn;

  static const List<String> _names = [
    'primaryButton',
    'secondaryButton',
    'outlineButton',
    'subtleButton',
    'transparentButton',
    'iconButton',
    'checkbox',
    'radio',
    'switchTheme',
    'textField',
    'tag',
    'slider',
    'segmentedButton',
    'tabList',
    'card',
    'listItem',
    'dialog',
    'bottomSheet',
    'menu',
    'toast',
    'tooltip',
    'badge',
    'avatar',
    'navigationBar',
    'navigationDrawer',
    'navigationRail',
    'appBar',
    'messageBar',
    'dataGrid',
    'table',
    'progressBar',
    'spinner',
    'breadcrumb',
    'pagination',
    'listGroup',
    'accordion',
    'popover',
    'teachingPopover',
    'toolbar',
    'calendar',
    'pickers',
    'tree',
    'persona',
    'presenceBadge',
    'skeleton',
    'rating',
    'image',
    'label',
    'divider',
    'carousel',
    'swipeActions',
    'fab',
    'actionSheet',
    'statusView',
    'charts',
    'kbd',
    'stat',
    'iconTile',
    'formField',
    'header',
    'signIn',
  ];

  List<Fluent2Style> get _all => [
    primaryButton,
    secondaryButton,
    outlineButton,
    subtleButton,
    transparentButton,
    iconButton,
    checkbox,
    radio,
    switchTheme,
    textField,
    tag,
    slider,
    segmentedButton,
    tabList,
    card,
    listItem,
    dialog,
    bottomSheet,
    menu,
    toast,
    tooltip,
    badge,
    avatar,
    navigationBar,
    navigationDrawer,
    navigationRail,
    appBar,
    messageBar,
    dataGrid,
    table,
    progressBar,
    spinner,
    breadcrumb,
    pagination,
    listGroup,
    accordion,
    popover,
    teachingPopover,
    toolbar,
    calendar,
    pickers,
    tree,
    persona,
    presenceBadge,
    skeleton,
    rating,
    image,
    label,
    divider,
    carousel,
    swipeActions,
    fab,
    actionSheet,
    statusView,
    charts,
    kbd,
    stat,
    iconTile,
    formField,
    header,
    signIn,
  ];

  static Fluent2ComponentThemes _of(List<Fluent2Style> s) =>
      Fluent2ComponentThemes(
        primaryButton: s[0],
        secondaryButton: s[1],
        outlineButton: s[2],
        subtleButton: s[3],
        transparentButton: s[4],
        iconButton: s[5],
        checkbox: s[6],
        radio: s[7],
        switchTheme: s[8],
        textField: s[9],
        tag: s[10],
        slider: s[11],
        segmentedButton: s[12],
        tabList: s[13],
        card: s[14],
        listItem: s[15],
        dialog: s[16],
        bottomSheet: s[17],
        menu: s[18],
        toast: s[19],
        tooltip: s[20],
        badge: s[21],
        avatar: s[22],
        navigationBar: s[23],
        navigationDrawer: s[24],
        navigationRail: s[25],
        appBar: s[26],
        messageBar: s[27],
        dataGrid: s[28],
        table: s[29],
        progressBar: s[30],
        spinner: s[31],
        breadcrumb: s[32],
        pagination: s[33],
        listGroup: s[34],
        accordion: s[35],
        popover: s[36],
        teachingPopover: s[37],
        toolbar: s[38],
        calendar: s[39],
        pickers: s[40],
        tree: s[41],
        persona: s[42],
        presenceBadge: s[43],
        skeleton: s[44],
        rating: s[45],
        image: s[46],
        label: s[47],
        divider: s[48],
        carousel: s[49],
        swipeActions: s[50],
        fab: s[51],
        actionSheet: s[52],
        statusView: s[53],
        charts: s[54],
        kbd: s[55],
        stat: s[56],
        iconTile: s[57],
        formField: s[58],
        header: s[59],
        signIn: s[60],
      );

  /// True when every theme is empty.
  bool get isEmpty => _all.every((s) => s.isEmpty);

  /// This with the named themes changed.
  Fluent2ComponentThemes copyWith({
    Fluent2Style? primaryButton,
    Fluent2Style? secondaryButton,
    Fluent2Style? outlineButton,
    Fluent2Style? subtleButton,
    Fluent2Style? transparentButton,
    Fluent2Style? iconButton,
    Fluent2Style? checkbox,
    Fluent2Style? radio,
    Fluent2Style? switchTheme,
    Fluent2Style? textField,
    Fluent2Style? tag,
    Fluent2Style? slider,
    Fluent2Style? segmentedButton,
    Fluent2Style? tabList,
    Fluent2Style? card,
    Fluent2Style? listItem,
    Fluent2Style? dialog,
    Fluent2Style? bottomSheet,
    Fluent2Style? menu,
    Fluent2Style? toast,
    Fluent2Style? tooltip,
    Fluent2Style? badge,
    Fluent2Style? avatar,
    Fluent2Style? navigationBar,
    Fluent2Style? navigationDrawer,
    Fluent2Style? navigationRail,
    Fluent2Style? appBar,
    Fluent2Style? messageBar,
    Fluent2Style? dataGrid,
    Fluent2Style? table,
    Fluent2Style? progressBar,
    Fluent2Style? spinner,
    Fluent2Style? breadcrumb,
    Fluent2Style? pagination,
    Fluent2Style? listGroup,
    Fluent2Style? accordion,
    Fluent2Style? popover,
    Fluent2Style? teachingPopover,
    Fluent2Style? toolbar,
    Fluent2Style? calendar,
    Fluent2Style? pickers,
    Fluent2Style? tree,
    Fluent2Style? persona,
    Fluent2Style? presenceBadge,
    Fluent2Style? skeleton,
    Fluent2Style? rating,
    Fluent2Style? image,
    Fluent2Style? label,
    Fluent2Style? divider,
    Fluent2Style? carousel,
    Fluent2Style? swipeActions,
    Fluent2Style? fab,
    Fluent2Style? actionSheet,
    Fluent2Style? statusView,
    Fluent2Style? charts,
    Fluent2Style? kbd,
    Fluent2Style? stat,
    Fluent2Style? iconTile,
    Fluent2Style? formField,
    Fluent2Style? header,
    Fluent2Style? signIn,
  }) => Fluent2ComponentThemes(
    primaryButton: primaryButton ?? this.primaryButton,
    secondaryButton: secondaryButton ?? this.secondaryButton,
    outlineButton: outlineButton ?? this.outlineButton,
    subtleButton: subtleButton ?? this.subtleButton,
    transparentButton: transparentButton ?? this.transparentButton,
    iconButton: iconButton ?? this.iconButton,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    textField: textField ?? this.textField,
    tag: tag ?? this.tag,
    slider: slider ?? this.slider,
    segmentedButton: segmentedButton ?? this.segmentedButton,
    tabList: tabList ?? this.tabList,
    card: card ?? this.card,
    listItem: listItem ?? this.listItem,
    dialog: dialog ?? this.dialog,
    bottomSheet: bottomSheet ?? this.bottomSheet,
    menu: menu ?? this.menu,
    toast: toast ?? this.toast,
    tooltip: tooltip ?? this.tooltip,
    badge: badge ?? this.badge,
    avatar: avatar ?? this.avatar,
    navigationBar: navigationBar ?? this.navigationBar,
    navigationDrawer: navigationDrawer ?? this.navigationDrawer,
    navigationRail: navigationRail ?? this.navigationRail,
    appBar: appBar ?? this.appBar,
    messageBar: messageBar ?? this.messageBar,
    dataGrid: dataGrid ?? this.dataGrid,
    table: table ?? this.table,
    progressBar: progressBar ?? this.progressBar,
    spinner: spinner ?? this.spinner,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    pagination: pagination ?? this.pagination,
    listGroup: listGroup ?? this.listGroup,
    accordion: accordion ?? this.accordion,
    popover: popover ?? this.popover,
    teachingPopover: teachingPopover ?? this.teachingPopover,
    toolbar: toolbar ?? this.toolbar,
    calendar: calendar ?? this.calendar,
    pickers: pickers ?? this.pickers,
    tree: tree ?? this.tree,
    persona: persona ?? this.persona,
    presenceBadge: presenceBadge ?? this.presenceBadge,
    skeleton: skeleton ?? this.skeleton,
    rating: rating ?? this.rating,
    image: image ?? this.image,
    label: label ?? this.label,
    divider: divider ?? this.divider,
    carousel: carousel ?? this.carousel,
    swipeActions: swipeActions ?? this.swipeActions,
    fab: fab ?? this.fab,
    actionSheet: actionSheet ?? this.actionSheet,
    statusView: statusView ?? this.statusView,
    charts: charts ?? this.charts,
    kbd: kbd ?? this.kbd,
    stat: stat ?? this.stat,
    iconTile: iconTile ?? this.iconTile,
    formField: formField ?? this.formField,
    header: header ?? this.header,
    signIn: signIn ?? this.signIn,
  );

  /// This with each of [other]'s themes merged over this one's
  /// ([RawStyle.merge]): [other]'s slots win where it sets them.
  Fluent2ComponentThemes merge(Fluent2ComponentThemes? other) {
    if (other == null) return this;
    final x = _all, y = other._all;
    return _of([for (var i = 0; i < x.length; i++) x[i].merge(y[i])]);
  }

  /// Between [a] and [b], theme by theme.
  static Fluent2ComponentThemes lerp(
    Fluent2ComponentThemes a,
    Fluent2ComponentThemes b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    final x = a._all, y = b._all;
    return _of([
      for (var i = 0; i < x.length; i++) Fluent2Style.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Fluent2ComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < _names.length; i++) {
      properties.add(
        DiagnosticsProperty<Fluent2Style>(
          _names[i],
          all[i],
          defaultValue: const Fluent2Style(),
        ),
      );
    }
  }
}

/// The states a painted part is in, for its style.
///
/// ```dart
/// final states = fluent2States(enabled: onPressed != null, hovered: hovered);
/// ```
Set<WidgetState> fluent2States({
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
