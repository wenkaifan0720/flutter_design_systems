// The per-part style, as Material's ButtonStyle has it, and the component
// themes that carry one per part. Every slot is a WidgetStateProperty and
// null means "the look's own", so a theme that sets none draws Frosted as
// it was designed.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf;

/// How one part is drawn, slot by slot, as Material's `ButtonStyle` does:
/// ui_core's [RawStyle], every look's one style. Each slot is a
/// [WidgetStateProperty] resolved against the part's states (hovered,
/// focused, pressed, selected, disabled, error), and each null slot the
/// look's own. Set one theme-wide in [FrostedComponentThemes]
/// (`FrostedThemeData.components`) or on one widget through its `style:`;
/// the widget's wins, then the theme's, then the theme's knobs, then the
/// look.
///
/// ```dart
/// FrostedButton(
///   onPressed: save,
///   style: FrostedStyle(
///     fill: WidgetStatePropertyAll(Color(0xFF1F6FEB)),
///     shape: WidgetStatePropertyAll(StadiumBorder()),
///   ),
///   child: Text('Save'),
/// )
/// ```
typedef FrostedStyle = RawStyle;

/// A part's style layers (its own `style:`, then its component theme's)
/// read at its states: ui_core's [RawStyleOf].
typedef FrostedStyleOf = RawStyleOf;

/// One [FrostedStyle] per part, theme-wide, as Material's component themes
/// are: `FrostedThemeData.components`. A widget's own `style:` wins over its
/// theme's.
///
/// ```dart
/// final theme = FrostedThemeData.opal().copyWith(
///   components: const FrostedComponentThemes(
///     card: FrostedStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(24))),
///   ),
/// );
/// ```
@immutable
class FrostedComponentThemes with Diagnosticable {
  /// The themes, each empty unless named.
  const FrostedComponentThemes({
    this.button = const FrostedStyle(),
    this.iconButton = const FrostedStyle(),
    this.textField = const FrostedStyle(),
    this.checkbox = const FrostedStyle(),
    this.radio = const FrostedStyle(),
    this.switchTheme = const FrostedStyle(),
    this.slider = const FrostedStyle(),
    this.chip = const FrostedStyle(),
    this.segmentedButton = const FrostedStyle(),
    this.tabBar = const FrostedStyle(),
    this.listTile = const FrostedStyle(),
    this.card = const FrostedStyle(),
    this.dialog = const FrostedStyle(),
    this.sheet = const FrostedStyle(),
    this.menu = const FrostedStyle(),
    this.snackBar = const FrostedStyle(),
    this.tooltip = const FrostedStyle(),
    this.navigationBar = const FrostedStyle(),
    this.badge = const FrostedStyle(),
    this.avatar = const FrostedStyle(),
    this.option = const FrostedStyle(),
    this.numberField = const FrostedStyle(),
    this.datePicker = const FrostedStyle(),
    this.timePicker = const FrostedStyle(),
    this.appBar = const FrostedStyle(),
    this.navigationDrawer = const FrostedStyle(),
    this.navigationRail = const FrostedStyle(),
    this.popover = const FrostedStyle(),
    this.hoverCard = const FrostedStyle(),
    this.menuBar = const FrostedStyle(),
    this.contextMenu = const FrostedStyle(),
    this.command = const FrostedStyle(),
    this.splitButton = const FrostedStyle(),
    this.toggleGroup = const FrostedStyle(),
    this.buttonGroup = const FrostedStyle(),
    this.kbd = const FrostedStyle(),
    this.link = const FrostedStyle(),
    this.banner = const FrostedStyle(),
    this.note = const FrostedStyle(),
    this.sectionHeader = const FrostedStyle(),
    this.keyValue = const FrostedStyle(),
    this.listSection = const FrostedStyle(),
    this.row = const FrostedStyle(),
    this.divider = const FrostedStyle(),
    this.disclosure = const FrostedStyle(),
    this.timeline = const FrostedStyle(),
    this.table = const FrostedStyle(),
    this.tree = const FrostedStyle(),
    this.breadcrumb = const FrostedStyle(),
    this.pagination = const FrostedStyle(),
    this.stepProgress = const FrostedStyle(),
    this.pageDots = const FrostedStyle(),
    this.calendar = const FrostedStyle(),
    this.progress = const FrostedStyle(),
    this.skeleton = const FrostedStyle(),
    this.rating = const FrostedStyle(),
    this.fileUpload = const FrostedStyle(),
    this.statusView = const FrostedStyle(),
    this.mark = const FrostedStyle(),
    this.tag = const FrostedStyle(),
    this.meter = const FrostedStyle(),
    this.charts = const FrostedStyle(),
    this.walletCard = const FrostedStyle(),
    this.goal = const FrostedStyle(),
    this.pane = const FrostedStyle(),
    this.form = const FrostedStyle(),
    this.signIn = const FrostedStyle(),
    this.composer = const FrostedStyle(),
    this.colorPicker = const FrostedStyle(),
    this.swipeActions = const FrostedStyle(),
    this.actionBar = const FrostedStyle(),
    this.carousel = const FrostedStyle(),
    this.scrollArea = const FrostedStyle(),
    this.header = const FrostedStyle(),
    this.media = const FrostedStyle(),
    this.avatarGroup = const FrostedStyle(),
    this.actionTiles = const FrostedStyle(),
    this.choiceGroup = const FrostedStyle(),
    this.scaffold = const FrostedStyle(),
    this.surface = const FrostedStyle(),
    this.actionSheet = const FrostedStyle(),
    this.combobox = const FrostedStyle(),
    this.wheelPicker = const FrostedStyle(),
    this.menuList = const FrostedStyle(),
    this.money = const FrostedStyle(),
  });

  /// Buttons: every variant's typeface, its text and glyph. Its shape and
  /// corners shape every variant, the text colour act too.
  final FrostedStyle button;

  /// Icon buttons: the round of glass and its glyph.
  final FrostedStyle iconButton;

  /// Fields and wells: text fields, the search pill, selects and the number field's well.
  final FrostedStyle textField;

  /// Checkboxes: the box and its tick.
  final FrostedStyle checkbox;

  /// Radios: the ring and its dot.
  final FrostedStyle radio;

  /// Switches: the track (fill), the knob (foreground).
  final FrostedStyle switchTheme;

  /// Sliders: the tube (fill up to the value), the knob (foreground).
  final FrostedStyle slider;

  /// Chips and tags.
  final FrostedStyle chip;

  /// Segmented buttons: the trough (side, shape) and the chosen thumb (fill, foreground).
  final FrostedStyle segmentedButton;

  /// Tab bars: the trough and the chosen tab.
  final FrostedStyle tabBar;

  /// List tiles: a row's fill, padding and its pressed state.
  final FrostedStyle listTile;

  /// Cards: the frosted tile.
  final FrostedStyle card;

  /// Dialogs.
  final FrostedStyle dialog;

  /// Bottom and side sheets.
  final FrostedStyle sheet;

  /// Menus and popovers.
  final FrostedStyle menu;

  /// Snack bars (toasts).
  final FrostedStyle snackBar;

  /// Tooltips.
  final FrostedStyle tooltip;

  /// The navigation bar, rail and drawer.
  final FrostedStyle navigationBar;

  /// Badges: the count's pill.
  final FrostedStyle badge;

  /// Avatars: the pearl the initials stand on.
  final FrostedStyle avatar;

  /// Options a person picks from: a sheet's options, quick amounts, icon choices, picker cells.
  final FrostedStyle option;

  /// The number field's minus and plus rounds.
  final FrostedStyle numberField;

  /// A date picker's day cells.
  final FrostedStyle datePicker;

  /// A time picker's cells.
  final FrostedStyle timePicker;

  /// The top bar and what stands in it: the back control, the account marks, the bell, a bar action.
  final FrostedStyle appBar;

  /// The sidebar and its actions.
  final FrostedStyle navigationDrawer;

  /// The navigation rail.
  final FrostedStyle navigationRail;

  /// Popovers.
  final FrostedStyle popover;

  /// Hover cards.
  final FrostedStyle hoverCard;

  /// The menu bar.
  final FrostedStyle menuBar;

  /// Context menus.
  final FrostedStyle contextMenu;

  /// The command palette.
  final FrostedStyle command;

  /// Split buttons.
  final FrostedStyle splitButton;

  /// Toggle groups.
  final FrostedStyle toggleGroup;

  /// Button groups and button rows.
  final FrostedStyle buttonGroup;

  /// Keyboard keys.
  final FrostedStyle kbd;

  /// Links.
  final FrostedStyle link;

  /// Banners.
  final FrostedStyle banner;

  /// Notes, nudges, insights and suggestions.
  final FrostedStyle note;

  /// Section, card and day headers and the month divider.
  final FrostedStyle sectionHeader;

  /// Key-value rows and description lists.
  final FrostedStyle keyValue;

  /// List sections, row groups and reorderable lists.
  final FrostedStyle listSection;

  /// Rows that are not list tiles: a transaction row, a row end, a check row, a picker row, a search link.
  final FrostedStyle row;

  /// Dividers.
  final FrostedStyle divider;

  /// Disclosures.
  final FrostedStyle disclosure;

  /// Timelines.
  final FrostedStyle timeline;

  /// Tables and data tables.
  final FrostedStyle table;

  /// Tree views.
  final FrostedStyle tree;

  /// Breadcrumbs.
  final FrostedStyle breadcrumb;

  /// Pagination.
  final FrostedStyle pagination;

  /// Step progress.
  final FrostedStyle stepProgress;

  /// Page dots.
  final FrostedStyle pageDots;

  /// Calendars, range pickers, the month switch and the week strip.
  final FrostedStyle calendar;

  /// Progress indicators and the refresh indicator.
  final FrostedStyle progress;

  /// Skeletons.
  final FrostedStyle skeleton;

  /// Ratings.
  final FrostedStyle rating;

  /// File uploads.
  final FrostedStyle fileUpload;

  /// Loading, error, empty and status views.
  final FrostedStyle statusView;

  /// Marks: monograms, icon marks, date blocks, swatches, people, the wordmark, dots.
  final FrostedStyle mark;

  /// Tags.
  final FrostedStyle tag;

  /// Meters, bars and the money comparisons drawn as bars.
  final FrostedStyle meter;

  /// Charts and their legends and keys.
  final FrostedStyle charts;

  /// Payment cards and their number.
  final FrostedStyle walletCard;

  /// Goal cards and rows.
  final FrostedStyle goal;

  /// Panes, mosaics and the browse, account and ticket cards.
  final FrostedStyle pane;

  /// Form rows, sections, groups and fields that hold other fields.
  final FrostedStyle form;

  /// Sign-in buttons.
  final FrostedStyle signIn;

  /// The composer.
  final FrostedStyle composer;

  /// The colour picker.
  final FrostedStyle colorPicker;

  /// Swipe actions.
  final FrostedStyle swipeActions;

  /// The action bar.
  final FrostedStyle actionBar;

  /// Carousels.
  final FrostedStyle carousel;

  /// Scroll areas and resizable panes.
  final FrostedStyle scrollArea;

  /// Page, detail, profile and record headers and heroes.
  final FrostedStyle header;

  /// Media and media grids.
  final FrostedStyle media;

  /// Avatar groups.
  final FrostedStyle avatarGroup;

  /// Quick actions and action tiles.
  final FrostedStyle actionTiles;

  /// Groups of choices: quick amounts, the icon picker, filter chips, radio groups.
  final FrostedStyle choiceGroup;

  /// The scaffold.
  final FrostedStyle scaffold;

  /// Glass surfaces.
  final FrostedStyle surface;

  /// Action sheets.
  final FrostedStyle actionSheet;

  /// Comboboxes and multi-selects.
  final FrostedStyle combobox;

  /// Wheel pickers.
  final FrostedStyle wheelPicker;

  /// Menus shown in place.
  final FrostedStyle menuList;

  /// Money figures, percents, stats and counters.
  final FrostedStyle money;

  static const List<String> _names = [
    'button',
    'iconButton',
    'textField',
    'checkbox',
    'radio',
    'switchTheme',
    'slider',
    'chip',
    'segmentedButton',
    'tabBar',
    'listTile',
    'card',
    'dialog',
    'sheet',
    'menu',
    'snackBar',
    'tooltip',
    'navigationBar',
    'badge',
    'avatar',
    'option',
    'numberField',
    'datePicker',
    'timePicker',
    'appBar',
    'navigationDrawer',
    'navigationRail',
    'popover',
    'hoverCard',
    'menuBar',
    'contextMenu',
    'command',
    'splitButton',
    'toggleGroup',
    'buttonGroup',
    'kbd',
    'link',
    'banner',
    'note',
    'sectionHeader',
    'keyValue',
    'listSection',
    'row',
    'divider',
    'disclosure',
    'timeline',
    'table',
    'tree',
    'breadcrumb',
    'pagination',
    'stepProgress',
    'pageDots',
    'calendar',
    'progress',
    'skeleton',
    'rating',
    'fileUpload',
    'statusView',
    'mark',
    'tag',
    'meter',
    'charts',
    'walletCard',
    'goal',
    'pane',
    'form',
    'signIn',
    'composer',
    'colorPicker',
    'swipeActions',
    'actionBar',
    'carousel',
    'scrollArea',
    'header',
    'media',
    'avatarGroup',
    'actionTiles',
    'choiceGroup',
    'scaffold',
    'surface',
    'actionSheet',
    'combobox',
    'wheelPicker',
    'menuList',
    'money',
  ];

  List<FrostedStyle> get _all => [
    button,
    iconButton,
    textField,
    checkbox,
    radio,
    switchTheme,
    slider,
    chip,
    segmentedButton,
    tabBar,
    listTile,
    card,
    dialog,
    sheet,
    menu,
    snackBar,
    tooltip,
    navigationBar,
    badge,
    avatar,
    option,
    numberField,
    datePicker,
    timePicker,
    appBar,
    navigationDrawer,
    navigationRail,
    popover,
    hoverCard,
    menuBar,
    contextMenu,
    command,
    splitButton,
    toggleGroup,
    buttonGroup,
    kbd,
    link,
    banner,
    note,
    sectionHeader,
    keyValue,
    listSection,
    row,
    divider,
    disclosure,
    timeline,
    table,
    tree,
    breadcrumb,
    pagination,
    stepProgress,
    pageDots,
    calendar,
    progress,
    skeleton,
    rating,
    fileUpload,
    statusView,
    mark,
    tag,
    meter,
    charts,
    walletCard,
    goal,
    pane,
    form,
    signIn,
    composer,
    colorPicker,
    swipeActions,
    actionBar,
    carousel,
    scrollArea,
    header,
    media,
    avatarGroup,
    actionTiles,
    choiceGroup,
    scaffold,
    surface,
    actionSheet,
    combobox,
    wheelPicker,
    menuList,
    money,
  ];

  /// This with the named themes replaced.
  FrostedComponentThemes copyWith({
    FrostedStyle? button,
    FrostedStyle? iconButton,
    FrostedStyle? textField,
    FrostedStyle? checkbox,
    FrostedStyle? radio,
    FrostedStyle? switchTheme,
    FrostedStyle? slider,
    FrostedStyle? chip,
    FrostedStyle? segmentedButton,
    FrostedStyle? tabBar,
    FrostedStyle? listTile,
    FrostedStyle? card,
    FrostedStyle? dialog,
    FrostedStyle? sheet,
    FrostedStyle? menu,
    FrostedStyle? snackBar,
    FrostedStyle? tooltip,
    FrostedStyle? navigationBar,
    FrostedStyle? badge,
    FrostedStyle? avatar,
    FrostedStyle? option,
    FrostedStyle? numberField,
    FrostedStyle? datePicker,
    FrostedStyle? timePicker,
    FrostedStyle? appBar,
    FrostedStyle? navigationDrawer,
    FrostedStyle? navigationRail,
    FrostedStyle? popover,
    FrostedStyle? hoverCard,
    FrostedStyle? menuBar,
    FrostedStyle? contextMenu,
    FrostedStyle? command,
    FrostedStyle? splitButton,
    FrostedStyle? toggleGroup,
    FrostedStyle? buttonGroup,
    FrostedStyle? kbd,
    FrostedStyle? link,
    FrostedStyle? banner,
    FrostedStyle? note,
    FrostedStyle? sectionHeader,
    FrostedStyle? keyValue,
    FrostedStyle? listSection,
    FrostedStyle? row,
    FrostedStyle? divider,
    FrostedStyle? disclosure,
    FrostedStyle? timeline,
    FrostedStyle? table,
    FrostedStyle? tree,
    FrostedStyle? breadcrumb,
    FrostedStyle? pagination,
    FrostedStyle? stepProgress,
    FrostedStyle? pageDots,
    FrostedStyle? calendar,
    FrostedStyle? progress,
    FrostedStyle? skeleton,
    FrostedStyle? rating,
    FrostedStyle? fileUpload,
    FrostedStyle? statusView,
    FrostedStyle? mark,
    FrostedStyle? tag,
    FrostedStyle? meter,
    FrostedStyle? charts,
    FrostedStyle? walletCard,
    FrostedStyle? goal,
    FrostedStyle? pane,
    FrostedStyle? form,
    FrostedStyle? signIn,
    FrostedStyle? composer,
    FrostedStyle? colorPicker,
    FrostedStyle? swipeActions,
    FrostedStyle? actionBar,
    FrostedStyle? carousel,
    FrostedStyle? scrollArea,
    FrostedStyle? header,
    FrostedStyle? media,
    FrostedStyle? avatarGroup,
    FrostedStyle? actionTiles,
    FrostedStyle? choiceGroup,
    FrostedStyle? scaffold,
    FrostedStyle? surface,
    FrostedStyle? actionSheet,
    FrostedStyle? combobox,
    FrostedStyle? wheelPicker,
    FrostedStyle? menuList,
    FrostedStyle? money,
  }) => FrostedComponentThemes(
    button: button ?? this.button,
    iconButton: iconButton ?? this.iconButton,
    textField: textField ?? this.textField,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    slider: slider ?? this.slider,
    chip: chip ?? this.chip,
    segmentedButton: segmentedButton ?? this.segmentedButton,
    tabBar: tabBar ?? this.tabBar,
    listTile: listTile ?? this.listTile,
    card: card ?? this.card,
    dialog: dialog ?? this.dialog,
    sheet: sheet ?? this.sheet,
    menu: menu ?? this.menu,
    snackBar: snackBar ?? this.snackBar,
    tooltip: tooltip ?? this.tooltip,
    navigationBar: navigationBar ?? this.navigationBar,
    badge: badge ?? this.badge,
    avatar: avatar ?? this.avatar,
    option: option ?? this.option,
    numberField: numberField ?? this.numberField,
    datePicker: datePicker ?? this.datePicker,
    timePicker: timePicker ?? this.timePicker,
    appBar: appBar ?? this.appBar,
    navigationDrawer: navigationDrawer ?? this.navigationDrawer,
    navigationRail: navigationRail ?? this.navigationRail,
    popover: popover ?? this.popover,
    hoverCard: hoverCard ?? this.hoverCard,
    menuBar: menuBar ?? this.menuBar,
    contextMenu: contextMenu ?? this.contextMenu,
    command: command ?? this.command,
    splitButton: splitButton ?? this.splitButton,
    toggleGroup: toggleGroup ?? this.toggleGroup,
    buttonGroup: buttonGroup ?? this.buttonGroup,
    kbd: kbd ?? this.kbd,
    link: link ?? this.link,
    banner: banner ?? this.banner,
    note: note ?? this.note,
    sectionHeader: sectionHeader ?? this.sectionHeader,
    keyValue: keyValue ?? this.keyValue,
    listSection: listSection ?? this.listSection,
    row: row ?? this.row,
    divider: divider ?? this.divider,
    disclosure: disclosure ?? this.disclosure,
    timeline: timeline ?? this.timeline,
    table: table ?? this.table,
    tree: tree ?? this.tree,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    pagination: pagination ?? this.pagination,
    stepProgress: stepProgress ?? this.stepProgress,
    pageDots: pageDots ?? this.pageDots,
    calendar: calendar ?? this.calendar,
    progress: progress ?? this.progress,
    skeleton: skeleton ?? this.skeleton,
    rating: rating ?? this.rating,
    fileUpload: fileUpload ?? this.fileUpload,
    statusView: statusView ?? this.statusView,
    mark: mark ?? this.mark,
    tag: tag ?? this.tag,
    meter: meter ?? this.meter,
    charts: charts ?? this.charts,
    walletCard: walletCard ?? this.walletCard,
    goal: goal ?? this.goal,
    pane: pane ?? this.pane,
    form: form ?? this.form,
    signIn: signIn ?? this.signIn,
    composer: composer ?? this.composer,
    colorPicker: colorPicker ?? this.colorPicker,
    swipeActions: swipeActions ?? this.swipeActions,
    actionBar: actionBar ?? this.actionBar,
    carousel: carousel ?? this.carousel,
    scrollArea: scrollArea ?? this.scrollArea,
    header: header ?? this.header,
    media: media ?? this.media,
    avatarGroup: avatarGroup ?? this.avatarGroup,
    actionTiles: actionTiles ?? this.actionTiles,
    choiceGroup: choiceGroup ?? this.choiceGroup,
    scaffold: scaffold ?? this.scaffold,
    surface: surface ?? this.surface,
    actionSheet: actionSheet ?? this.actionSheet,
    combobox: combobox ?? this.combobox,
    wheelPicker: wheelPicker ?? this.wheelPicker,
    menuList: menuList ?? this.menuList,
    money: money ?? this.money,
  );

  /// Between [a] and [b], part by part.
  static FrostedComponentThemes lerp(
    FrostedComponentThemes a,
    FrostedComponentThemes b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    FrostedStyle l(FrostedStyle x, FrostedStyle y) =>
        FrostedStyle.lerp(x, y, t) ?? const FrostedStyle();
    return FrostedComponentThemes(
      button: l(a.button, b.button),
      iconButton: l(a.iconButton, b.iconButton),
      textField: l(a.textField, b.textField),
      checkbox: l(a.checkbox, b.checkbox),
      radio: l(a.radio, b.radio),
      switchTheme: l(a.switchTheme, b.switchTheme),
      slider: l(a.slider, b.slider),
      chip: l(a.chip, b.chip),
      segmentedButton: l(a.segmentedButton, b.segmentedButton),
      tabBar: l(a.tabBar, b.tabBar),
      listTile: l(a.listTile, b.listTile),
      card: l(a.card, b.card),
      dialog: l(a.dialog, b.dialog),
      sheet: l(a.sheet, b.sheet),
      menu: l(a.menu, b.menu),
      snackBar: l(a.snackBar, b.snackBar),
      tooltip: l(a.tooltip, b.tooltip),
      navigationBar: l(a.navigationBar, b.navigationBar),
      badge: l(a.badge, b.badge),
      avatar: l(a.avatar, b.avatar),
      option: l(a.option, b.option),
      numberField: l(a.numberField, b.numberField),
      datePicker: l(a.datePicker, b.datePicker),
      timePicker: l(a.timePicker, b.timePicker),
      appBar: l(a.appBar, b.appBar),
      navigationDrawer: l(a.navigationDrawer, b.navigationDrawer),
      navigationRail: l(a.navigationRail, b.navigationRail),
      popover: l(a.popover, b.popover),
      hoverCard: l(a.hoverCard, b.hoverCard),
      menuBar: l(a.menuBar, b.menuBar),
      contextMenu: l(a.contextMenu, b.contextMenu),
      command: l(a.command, b.command),
      splitButton: l(a.splitButton, b.splitButton),
      toggleGroup: l(a.toggleGroup, b.toggleGroup),
      buttonGroup: l(a.buttonGroup, b.buttonGroup),
      kbd: l(a.kbd, b.kbd),
      link: l(a.link, b.link),
      banner: l(a.banner, b.banner),
      note: l(a.note, b.note),
      sectionHeader: l(a.sectionHeader, b.sectionHeader),
      keyValue: l(a.keyValue, b.keyValue),
      listSection: l(a.listSection, b.listSection),
      row: l(a.row, b.row),
      divider: l(a.divider, b.divider),
      disclosure: l(a.disclosure, b.disclosure),
      timeline: l(a.timeline, b.timeline),
      table: l(a.table, b.table),
      tree: l(a.tree, b.tree),
      breadcrumb: l(a.breadcrumb, b.breadcrumb),
      pagination: l(a.pagination, b.pagination),
      stepProgress: l(a.stepProgress, b.stepProgress),
      pageDots: l(a.pageDots, b.pageDots),
      calendar: l(a.calendar, b.calendar),
      progress: l(a.progress, b.progress),
      skeleton: l(a.skeleton, b.skeleton),
      rating: l(a.rating, b.rating),
      fileUpload: l(a.fileUpload, b.fileUpload),
      statusView: l(a.statusView, b.statusView),
      mark: l(a.mark, b.mark),
      tag: l(a.tag, b.tag),
      meter: l(a.meter, b.meter),
      charts: l(a.charts, b.charts),
      walletCard: l(a.walletCard, b.walletCard),
      goal: l(a.goal, b.goal),
      pane: l(a.pane, b.pane),
      form: l(a.form, b.form),
      signIn: l(a.signIn, b.signIn),
      composer: l(a.composer, b.composer),
      colorPicker: l(a.colorPicker, b.colorPicker),
      swipeActions: l(a.swipeActions, b.swipeActions),
      actionBar: l(a.actionBar, b.actionBar),
      carousel: l(a.carousel, b.carousel),
      scrollArea: l(a.scrollArea, b.scrollArea),
      header: l(a.header, b.header),
      media: l(a.media, b.media),
      avatarGroup: l(a.avatarGroup, b.avatarGroup),
      actionTiles: l(a.actionTiles, b.actionTiles),
      choiceGroup: l(a.choiceGroup, b.choiceGroup),
      scaffold: l(a.scaffold, b.scaffold),
      surface: l(a.surface, b.surface),
      actionSheet: l(a.actionSheet, b.actionSheet),
      combobox: l(a.combobox, b.combobox),
      wheelPicker: l(a.wheelPicker, b.wheelPicker),
      menuList: l(a.menuList, b.menuList),
      money: l(a.money, b.money),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < all.length; i++) {
      properties.add(
        DiagnosticsProperty<FrostedStyle>(
          _names[i],
          all[i],
          defaultValue: const FrostedStyle(),
        ),
      );
    }
  }
}
