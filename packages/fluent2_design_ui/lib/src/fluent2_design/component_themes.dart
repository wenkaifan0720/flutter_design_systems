// How a part looks, slot by slot, and the component themes that carry one
// per part: what `Fluent2ThemeData` holds and lerps, as Material's
// `ThemeData` holds its component themes.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf;

/// How a component looks, like Material's `ButtonStyle`. Every property can depend on the component's states, such as
/// [WidgetState.hovered] or [WidgetState.disabled].
///
/// A component takes each property from its own `style` first, then from its theme in `Fluent2ThemeData`, then from
/// Fluent's defaults. A property that is null, or resolves to null for the current states, falls through to the next.
///
/// | property | what it sets |
/// |---|---|
/// | [backgroundColor] | the background colour |
/// | [foregroundColor] | the colour of text and icons |
/// | [sideColor] | the border's colour, at Fluent's width |
/// | [overlayColor] | a colour over the background while hovered, focused or pressed |
/// | [side] | the whole border, colour and width; it wins over [sideColor] |
/// | [shape] | the outline, from the corner scale or any [OutlinedBorder] |
/// | [padding] | the space between the border and the content |
/// | [minimumSize] | the least size of the surface; the tap target can be larger |
/// | [textStyle] | the text's style, merged over Fluent's; its colour comes from [foregroundColor] |
/// | [iconSize] | an icon's size |
///
/// A component uses `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`. Where it uses
/// others, its `style` says so.
///
/// This is ui_core's [RawStyle], which all our design systems share.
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

/// The styles of all components, as `ThemeData` holds Material's. Each is empty by default, which means Fluent's own.
@immutable
class Fluent2ComponentThemes with Diagnosticable {
  /// All empty unless given.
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
    this.swap = const Fluent2Style(),
    this.animatedRows = const Fluent2Style(),
    this.arrivingText = const Fluent2Style(),
    this.followEnd = const Fluent2Style(),
    this.codeBlock = const Fluent2Style(),
    this.soundBars = const Fluent2Style(),
    this.confirm = const Fluent2Style(),
    this.mentions = const Fluent2Style(),
    this.board = const Fluent2Style(),
    this.imageViewer = const Fluent2Style(),
    this.titleBar = const Fluent2Style(),
    this.menuBar = const Fluent2Style(),
    this.tabView = const Fluent2Style(),
  });

  /// The style of a primary button.
  final Fluent2Style primaryButton;

  /// The style of a secondary button, the default kind.
  final Fluent2Style secondaryButton;

  /// The style of an outline button.
  final Fluent2Style outlineButton;

  /// The style of a subtle button.
  final Fluent2Style subtleButton;

  /// The style of a transparent button.
  final Fluent2Style transparentButton;

  /// The style of an icon button, used before the one of its appearance.
  final Fluent2Style iconButton;

  /// The style of a check box.
  final Fluent2Style checkbox;

  /// The style of a radio button.
  final Fluent2Style radio;

  /// The style of a switch.
  final Fluent2Style switchTheme;

  /// The style of a field: text field, text area, search field, select, combobox, number field and the date picker's
  /// field.
  final Fluent2Style textField;

  /// The style of a tag.
  final Fluent2Style tag;

  /// The style of a slider.
  final Fluent2Style slider;

  /// The style of a segmented control.
  final Fluent2Style segmentedButton;

  /// The style of the tabs in a tab list.
  final Fluent2Style tabList;

  /// The style of a card.
  final Fluent2Style card;

  /// The style of a list row.
  final Fluent2Style listItem;

  /// The style of a dialog.
  final Fluent2Style dialog;

  /// The style of a bottom sheet.
  final Fluent2Style bottomSheet;

  /// The style of a menu.
  final Fluent2Style menu;

  /// The style of a toast.
  final Fluent2Style toast;

  /// The style of a tooltip.
  final Fluent2Style tooltip;

  /// The style of a badge.
  final Fluent2Style badge;

  /// The style of an avatar.
  final Fluent2Style avatar;

  /// The style of a tab bar on a phone.
  final Fluent2Style navigationBar;

  /// The style of the navigation pane and its items.
  final Fluent2Style navigationDrawer;

  /// The style of a navigation rail.
  final Fluent2Style navigationRail;

  /// The style of a top bar and its back button.
  final Fluent2Style appBar;

  /// The style of a message bar.
  final Fluent2Style messageBar;

  /// The style of a data grid.
  final Fluent2Style dataGrid;

  /// The style of a table and a description list.
  final Fluent2Style table;

  /// The style of a progress bar, a segmented bar and step progress.
  final Fluent2Style progressBar;

  /// The style of a spinner.
  final Fluent2Style spinner;

  /// The style of a breadcrumb.
  final Fluent2Style breadcrumb;

  /// The style of pagination and page dots.
  final Fluent2Style pagination;

  /// The style of a list group, a list section, a section header and a timeline.
  final Fluent2Style listGroup;

  /// The style of an accordion.
  final Fluent2Style accordion;

  /// The style of a popover and a flyout.
  final Fluent2Style popover;

  /// The style of a teaching popover.
  final Fluent2Style teachingPopover;

  /// The style of a toolbar, its groups and a bottom action bar.
  final Fluent2Style toolbar;

  /// The style of a calendar, a week strip and a date block.
  final Fluent2Style calendar;

  /// The style of the time, date range, wheel, colour and file pickers.
  final Fluent2Style pickers;

  /// The style of a tree.
  final Fluent2Style tree;

  /// The style of a persona and an avatar group.
  final Fluent2Style persona;

  /// The style of a presence badge.
  final Fluent2Style presenceBadge;

  /// The style of a skeleton.
  final Fluent2Style skeleton;

  /// The style of a rating.
  final Fluent2Style rating;

  /// The style of an image, a grid tile and a media grid.
  final Fluent2Style image;

  /// The style of a label and an info label.
  final Fluent2Style label;

  /// The style of a divider.
  final Fluent2Style divider;

  /// The style of a carousel.
  final Fluent2Style carousel;

  /// The style of a row with swipe actions.
  final Fluent2Style swipeActions;

  /// The style of a floating action button.
  final Fluent2Style fab;

  /// The style of an action sheet.
  final Fluent2Style actionSheet;

  /// The style of an empty, error or loading state.
  final Fluent2Style statusView;

  /// The style of the charts.
  final Fluent2Style charts;

  /// The style of a keyboard key.
  final Fluent2Style kbd;

  /// The style of a stat and a meta line.
  final Fluent2Style stat;

  /// The style of an icon tile.
  final Fluent2Style iconTile;

  /// The style of a form field and a form section.
  final Fluent2Style formField;

  /// The style of a page header, a detail header and a hero.
  final Fluent2Style header;

  /// The style of a sign-in button and a stack of them.
  final Fluent2Style signIn;

  /// The style of a swap, for its motion.
  final Fluent2Style swap;

  /// The style of animated rows, for their motion.
  final Fluent2Style animatedRows;

  /// The style of arriving text, for its motion.
  final Fluent2Style arrivingText;

  /// The style of the button that returns to the end of a list, for its motion.
  final Fluent2Style followEnd;

  /// The style of a code block.
  final Fluent2Style codeBlock;

  /// The style of sound bars.
  final Fluent2Style soundBars;

  /// The style of [Fluent2SlideToConfirm] and [Fluent2HoldToConfirm].
  final Fluent2Style confirm;

  /// The style of the list of [Fluent2Mentions].
  final Fluent2Style mentions;

  /// The style of a card on a [Fluent2Board].
  final Fluent2Style board;

  /// The style of the bars of [showFluent2ImageViewer].
  final Fluent2Style imageViewer;

  /// The style of the title bar of a window.
  final Fluent2Style titleBar;

  /// The style of a menu bar.
  final Fluent2Style menuBar;

  /// The style of the tabs of open documents.
  final Fluent2Style tabView;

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
    'swap',
    'animatedRows',
    'arrivingText',
    'followEnd',
    'codeBlock',
    'soundBars',
    'confirm',
    'mentions',
    'board',
    'imageViewer',
    'titleBar',
    'menuBar',
    'tabView',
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
    swap,
    animatedRows,
    arrivingText,
    followEnd,
    codeBlock,
    soundBars,
    confirm,
    mentions,
    board,
    imageViewer,
    titleBar,
    menuBar,
    tabView,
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
        swap: s[61],
        animatedRows: s[62],
        arrivingText: s[63],
        followEnd: s[64],
        codeBlock: s[65],
        soundBars: s[66],
        confirm: s[67],
        mentions: s[68],
        board: s[69],
        imageViewer: s[70],
        titleBar: s[71],
        menuBar: s[72],
        tabView: s[73],
      );

  /// Whether every style is empty.
  bool get isEmpty => _all.every((s) => s.isEmpty);

  /// A copy with the given styles replaced.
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
    Fluent2Style? swap,
    Fluent2Style? animatedRows,
    Fluent2Style? arrivingText,
    Fluent2Style? followEnd,
    Fluent2Style? codeBlock,
    Fluent2Style? soundBars,
    Fluent2Style? confirm,
    Fluent2Style? mentions,
    Fluent2Style? board,
    Fluent2Style? imageViewer,
    Fluent2Style? titleBar,
    Fluent2Style? menuBar,
    Fluent2Style? tabView,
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
    swap: swap ?? this.swap,
    animatedRows: animatedRows ?? this.animatedRows,
    arrivingText: arrivingText ?? this.arrivingText,
    followEnd: followEnd ?? this.followEnd,
    codeBlock: codeBlock ?? this.codeBlock,
    soundBars: soundBars ?? this.soundBars,
    confirm: confirm ?? this.confirm,
    mentions: mentions ?? this.mentions,
    board: board ?? this.board,
    imageViewer: imageViewer ?? this.imageViewer,
    titleBar: titleBar ?? this.titleBar,
    menuBar: menuBar ?? this.menuBar,
    tabView: tabView ?? this.tabView,
  );

  /// These styles with [other]'s merged over them ([RawStyle.merge]); where both set a property, [other]'s wins.
  Fluent2ComponentThemes merge(Fluent2ComponentThemes? other) {
    if (other == null) return this;
    final x = _all, y = other._all;
    return _of([for (var i = 0; i < x.length; i++) x[i].merge(y[i])]);
  }

  /// Between [a] and [b], style by style.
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

/// The set of states for resolving a style.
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
