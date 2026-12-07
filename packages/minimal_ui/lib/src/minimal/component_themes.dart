/// How one part looks, set on the widget (`style:`) or theme-wide (the
/// component themes on `MinimalThemeData`), as Material's `ButtonStyle` and
/// its themes are.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How one part looks: ui_core's [RawStyle], under Minimal's name. Every
/// slot resolves for the part's states ([WidgetState.disabled],
/// [WidgetState.hovered], [WidgetState.focused], [WidgetState.pressed],
/// [WidgetState.selected], [WidgetState.error]).
///
/// A part reads each slot from its own `style:` first, then from its
/// component theme on `MinimalThemeData`, then from the theme-wide knobs
/// (`shapes`, `density`, `typeface`), then from the look's own default. A
/// slot that is null, or resolves to null for the states at hand, falls
/// through to the next.
///
/// | slot | what it sets |
/// |---|---|
/// | `fill` | the surface or plate |
/// | `foreground` | the text and icons on it |
/// | `edge` | the border's colour, at the theme's `t.borderWidth` |
/// | `overlay` | the overlay over the surface while hovered or pressed |
/// | `side` | the whole border, colour and width; it wins over `edge` |
/// | `shape` | the outline: any [OutlinedBorder] |
/// | `padding` | the space between the border and what stands inside |
/// | `minimumSize` | the least the surface stands; its tap target stays the minimum tap target round it |
/// | `textStyle` | the text's style, merged over the look's (its colour comes from `foreground`) |
/// | `iconSize` | an icon's size |
///
/// Each part's doc says which slots it reads.
///
/// A field in error (a text field, a password field, an input group, a
/// combobox, the code boxes, a date field or pill) keeps its danger colour
/// on a `side` or `edge` the style gives alike in every state: the side's
/// width and style hold, its colour gives way. A side or edge given for
/// `WidgetState.error` itself is drawn as given.
///
/// ```dart
/// MinimalButton(
///   onPressed: save,
///   style: MinimalStyle(
///     shape: const WidgetStatePropertyAll(StadiumBorder()),
///     padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
///   ),
///   child: Text('Save'),
/// )
/// ```
typedef MinimalStyle = RawStyle;

/// Every component theme in one, as `ThemeData` holds Material's: what
/// `MinimalThemeData.components` carries and lerps. Each is null until an
/// app sets it, and a null one leaves its parts as the look draws them.
///
/// ```dart
/// final theme = MinimalThemeData.standard().copyWith(
///   components: const MinimalComponentThemes(
///     chip: MinimalStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
///   ),
/// );
/// ```
@immutable
class MinimalComponentThemes with Diagnosticable {
  /// The named themes; every other null.
  const MinimalComponentThemes({
    this.primaryButton,
    this.secondaryButton,
    this.ghostButton,
    this.destructiveButton,
    this.iconButton,
    this.textField,
    this.chip,
    this.checkbox,
    this.radio,
    this.switchTheme,
    this.slider,
    this.segmentedButton,
    this.card,
    this.listSection,
    this.dialog,
    this.bottomSheet,
    this.sheet,
    this.menu,
    this.snackBar,
    this.command,
    this.avatar,
    this.badge,
    this.tooltip,
    this.banner,
    this.listTile,
    this.appBar,
    this.navigationBar,
    this.navigationRail,
    this.navigationDrawer,
    this.tabBar,
    this.select,
    this.tag,
    this.table,
    this.divider,
    this.breadcrumb,
    this.progress,
    this.spinner,
    this.skeleton,
    this.meter,
    this.disclosure,
    this.pagination,
    this.pageDots,
    this.stepProgress,
    this.tree,
    this.statusView,
    this.statusIcon,
    this.priorityIcon,
    this.statusBadge,
    this.link,
    this.iconTile,
    this.codeBlock,
    this.kbd,
    this.stat,
    this.sectionHeader,
    this.formSection,
    this.formRow,
    this.inputRow,
    this.searchField,
    this.numberField,
    this.descriptionList,
    this.property,
    this.propertyPill,
    this.metaRow,
    this.actionBar,
    this.filter,
    this.filterBar,
    this.counter,
    this.rating,
    this.actionSheet,
    this.barChart,
    this.sparkline,
    this.lineChart,
    this.areaChart,
    this.pieChart,
    this.heatmap,
    this.segmentBar,
    this.weekDots,
    this.timeline,
    this.activity,
    this.avatarGroup,
    this.paletteSwatch,
    this.media,
    this.datePicker,
    this.calendar,
    this.dateRangePicker,
    this.carousel,
    this.colorPicker,
    this.composer,
    this.composerAction,
    this.fileUpload,
    this.resizable,
    this.swipeActions,
    this.dismissible,
  });

  /// `MinimalButton(variant: MinimalButtonVariant.primary)`, the default.
  final MinimalStyle? primaryButton;

  /// `MinimalButton(variant: MinimalButtonVariant.secondary)`.
  final MinimalStyle? secondaryButton;

  /// `MinimalButton(variant: MinimalButtonVariant.ghost)`.
  final MinimalStyle? ghostButton;

  /// `MinimalButton(variant: MinimalButtonVariant.destructive)`.
  final MinimalStyle? destructiveButton;

  /// `MinimalIconButton`.
  final MinimalStyle? iconButton;

  /// Every field box: text, search, select and number fields.
  final MinimalStyle? textField;

  /// `MinimalChip`. A `fill` for `WidgetState.selected` is the tinted pill
  /// Minimal never draws: a selected chip says it in colour and weight.
  final MinimalStyle? chip;

  /// `MinimalCheckbox`.
  final MinimalStyle? checkbox;

  /// The radio in `MinimalRadioGroup`.
  final MinimalStyle? radio;

  /// `MinimalSwitch`.
  final MinimalStyle? switchTheme;

  /// `MinimalSlider`.
  final MinimalStyle? slider;

  /// `MinimalSegmentedButton`. A `fill` for `WidgetState.selected` is the
  /// tinted pill Minimal never draws: the chosen segment says it in colour and
  /// weight on its plate.
  final MinimalStyle? segmentedButton;

  /// `MinimalCard`.
  final MinimalStyle? card;

  /// `MinimalListSection`'s grouped frame.
  final MinimalStyle? listSection;

  /// `MinimalDialog`.
  final MinimalStyle? dialog;

  /// `MinimalBottomSheet`.
  final MinimalStyle? bottomSheet;

  /// `MinimalSheet`, the side sheet.
  final MinimalStyle? sheet;

  /// `MinimalMenu`'s panel.
  final MinimalStyle? menu;

  /// `MinimalSnackBar`.
  final MinimalStyle? snackBar;

  /// `MinimalCommand`'s palette.
  final MinimalStyle? command;

  /// `MinimalAvatar`.
  final MinimalStyle? avatar;

  /// `MinimalBadge`.
  final MinimalStyle? badge;

  /// `MinimalTooltip`.
  final MinimalStyle? tooltip;

  /// `MinimalBanner`.
  final MinimalStyle? banner;

  /// `MinimalListTile`: a row's surface (its fill, selected or not), its title's
  /// colour and text style, its glyph's colour and size, its padding and height.
  final MinimalStyle? listTile;

  /// `MinimalAppBar`: the band's fill, its rule (`side` or `edge`), shape and
  /// lift, its padding and height, and the title's colour and text style.
  final MinimalStyle? appBar;

  /// `MinimalNavigationBar` and the app shell's bottom bar: the bar's background,
  /// rule, lift, padding and height, and each place's colour, glyph and type.
  final MinimalStyle? navigationBar;

  /// `MinimalNavigationRail` and the app shell's rail: the rail's background, rule,
  /// lift, padding and width, its places' outline, and each place's colour, glyph
  /// and type.
  final MinimalStyle? navigationRail;

  /// `MinimalNavigationDrawer` and the app shell's sidebar: the sidebar's
  /// background, rule, lift, padding and width, its rows' outline, and each row's
  /// colour, glyph and type.
  final MinimalStyle? navigationDrawer;

  /// `MinimalTabBar`: the strip's background, rule, lift, inset and height, the
  /// tabs' outline, and each tab's colour, glyph and type.
  final MinimalStyle? tabBar;

  /// `MinimalSelect`'s row: its surface, foot rule, space and height, the chosen
  /// value's colour, and the text style and glyphs.
  final MinimalStyle? select;

  /// `MinimalTag`: the pill's fill, edge, outline, lift, space and height, and
  /// its text's and glyph's colour, text style and size.
  final MinimalStyle? tag;

  /// `MinimalTable` and `MinimalDataTable`: the rows' fill (the selection
  /// overlay), rules, outline, space and height, and the cells' colour and text style.
  final MinimalStyle? table;

  /// `MinimalDivider`: the rule's colour and thickness, its extent and space,
  /// and a label's colour and text style.
  final MinimalStyle? divider;

  /// `MinimalBreadcrumb`: each crumb's colour (`selected` is the current step)
  /// and type, its press outline and space, and the band's height.
  final MinimalStyle? breadcrumb;

  /// `MinimalLinearProgressIndicator`: the track, the fill, the capsule, a
  /// ring and the bar's height.
  final MinimalStyle? progress;

  /// `MinimalCircularProgressIndicator`: the track, the arc and the diameter.
  final MinimalStyle? spinner;

  /// `MinimalSkeleton`: the block's grey, outline, border and size.
  final MinimalStyle? skeleton;

  /// `MinimalMeter`: the track, the fill while all is well, the bar's outline,
  /// border and height, and the text style.
  final MinimalStyle? meter;

  /// `MinimalDisclosure`: the row's surface, rule, outline, space and height, the
  /// title's colour and text style and the glyphs (`selected` while open).
  final MinimalStyle? disclosure;

  /// `MinimalPagination`: each page cell's surface, border, outline, space, size and
  /// number (`selected` is the current page), and the arrows' glyphs.
  final MinimalStyle? pagination;

  /// `MinimalPageDots`: the dots' fill (`selected` is the current page),
  /// outline, border, size and space.
  final MinimalStyle? pageDots;

  /// `MinimalStepProgress`: each step's circle, number and name (`selected`
  /// is the current step, `disabled` a step ahead).
  final MinimalStyle? stepProgress;

  /// `MinimalTreeView`: each row's surface, outline, border, space and height, its
  /// colour and text style and its glyph (`selected`, `hovered`, `focused` as the row
  /// is).
  final MinimalStyle? tree;

  /// `MinimalStatusView`, `MinimalLoadingState`, `MinimalErrorState` and
  /// `MinimalEmptyState`: the glyph, the title's colour and text style, the space, and an
  /// optional panel behind them (`error` for an error view).
  final MinimalStyle? statusView;

  /// `MinimalStatusIcon`: the glyph's colour and size, the press outline and
  /// tap target.
  final MinimalStyle? statusIcon;

  /// `MinimalPriorityIcon`: the bars' colour and size, the press outline and tap
  /// target.
  final MinimalStyle? priorityIcon;

  /// `MinimalStatusBadge`: the badge's surface, border, outline, space and size, the
  /// label's colour and text style and the dot.
  final MinimalStyle? statusBadge;

  /// `MinimalLink`: the text's colour and text style, the arrow, the press outline and
  /// tap target (`disabled` without an action).
  final MinimalStyle? link;

  /// `MinimalIconTile`: the square's fill, border, outline, lift and size, and the
  /// glyph.
  final MinimalStyle? iconTile;

  /// `MinimalCodeBlock`: the well's fill, border, outline, lift, space and size, the
  /// code's colour and text style and the copy glyph.
  final MinimalStyle? codeBlock;

  /// `MinimalKbd`: the cap's fill, border, outline, lift, space and size, and the
  /// key's colour, text style and glyph.
  final MinimalStyle? kbd;

  /// `MinimalStat`: a tile's surface, border, outline, lift, space and size, the
  /// value's colour and text style, the glyph and tap target (`selected` as a joined
  /// cell's filter).
  final MinimalStyle? stat;

  /// `MinimalSectionHeader`: the band's space and height, the label's colour and
  /// type, the chevron and tap target.
  final MinimalStyle? sectionHeader;

  /// `MinimalFormSection`: the title's colour and text style, the rule over the rows and
  /// the footer's space.
  final MinimalStyle? formSection;

  /// `MinimalFormRow`: the row's surface, rule, outline, space and height, the
  /// label's colour and text style, the glyph and tap target.
  final MinimalStyle? formRow;

  /// `MinimalInputRow`: the row's surface, rule (by `focused`, `error` and
  /// `disabled`), space and height, the value's colour and text style and the glyph.
  final MinimalStyle? inputRow;

  /// `MinimalSearchField`: the box's surface, border (by `focused` and `disabled`),
  /// outline, lift, space and height, the query's colour and text style and the glyphs.
  final MinimalStyle? searchField;

  /// `MinimalNumberField`: the box's surface, border, outline, lift and height, the
  /// figure's colour, text style and space and the minus and plus glyphs.
  final MinimalStyle? numberField;

  /// `MinimalDescriptionList`: the rule over its rows and their space, or a
  /// frame round them as one group.
  final MinimalStyle? descriptionList;

  /// `MinimalProperty`: the row's surface, rule, outline, space and height, the
  /// value's colour and text style, the glyph and tap target.
  final MinimalStyle? property;

  /// `MinimalPropertyPill`: the pill's surface, border (`selected` when set), outline,
  /// space and height, the label's colour and text style, the glyph and tap target.
  final MinimalStyle? propertyPill;

  /// `MinimalMetaRow`: the middle's colour and text style, the row's space and height.
  final MinimalStyle? metaRow;

  /// `MinimalActionBar`: the bar's surface, border, outline, lift, space and height
  /// (the floating card's, or a band of its own), the summary's colour and text style.
  final MinimalStyle? actionBar;

  /// `MinimalFilter`: the filter's surface, border (by `selected`, `hovered` and
  /// `disabled`), outline, space and height, the label's colour and text style and the
  /// glyph.
  final MinimalStyle? filter;

  /// `MinimalFilterBar`: the strip's band, the rule under it, its inset and
  /// height.
  final MinimalStyle? filterBar;

  /// `MinimalCounter`: the figure's colour and text style.
  final MinimalStyle? counter;

  /// `MinimalRating`: the stars' colour, outline and size and the focus outline.
  final MinimalStyle? rating;

  /// `MinimalActionSheet`: the card (over `bottomSheet`), the rows' rule, space,
  /// height, colour, text style, glyphs and tap targets.
  final MinimalStyle? actionSheet;

  /// `MinimalBarChart`: the bars' colour (`selected` the one read out), outline
  /// and height, the baseline and the axis labels' colour and text style.
  final MinimalStyle? barChart;

  /// `MinimalSparkline`: the line's colour and the box's height.
  final MinimalStyle? sparkline;

  /// `MinimalLineChart`: the rules, the labels' colour and text style, the background the
  /// points stand on, the plot's height and the chart's space.
  final MinimalStyle? lineChart;

  /// `MinimalAreaChart`: the rules, the labels' colour and text style, the background the
  /// points stand on, the plot's height and the chart's space.
  final MinimalStyle? areaChart;

  /// `MinimalPieChart`: the ring's track and gaps, the figure in the hole and
  /// the diameter.
  final MinimalStyle? pieChart;

  /// `MinimalHeatmap`: the days' colours, today's border, the square's size and the
  /// key's words.
  final MinimalStyle? heatmap;

  /// `MinimalSegmentBar`: the segments' colour (`selected` the filled ones),
  /// outline and thickness, the figure's colour and text style.
  final MinimalStyle? segmentBar;

  /// `MinimalWeekDots`: the squares' colour (`selected` the kept days), outline
  /// and size, today's ring.
  final MinimalStyle? weekDots;

  /// `MinimalTimeline`: the log's space, or a frame round it, and the empty
  /// line's colour and text style.
  final MinimalStyle? timeline;

  /// `MinimalActivity`: the entry's surface, rule, outline, space and height, the
  /// event's colour and text style and tap target.
  final MinimalStyle? activity;

  /// `MinimalAvatarGroup`: the ring round each avatar, the overflow disc and its
  /// figure, the circles' outline and size.
  final MinimalStyle? avatarGroup;

  /// `MinimalPaletteSwatch`: the tile's border, outline, lift and size.
  final MinimalStyle? paletteSwatch;

  /// `MinimalMedia`: the frame's outline, hairline, background, lift and size.
  final MinimalStyle? media;

  /// `MinimalDatePicker`: the value pills' (or boxes') surface, border (by `error` and
  /// `disabled`), outline, space and size, the value's colour and text style, the glyph
  /// and tap target.
  final MinimalStyle? datePicker;

  /// `MinimalCalendar` and the date range picker's panel: each day's mark
  /// (fill, border, outline, lift, overlay, size) and figure (colour, text style) by its state
  /// (`selected`, `disabled`, `hovered`, `pressed`, `focused`), and space round
  /// the grid.
  final MinimalStyle? calendar;

  /// `MinimalDateRangePicker`: the field's surface, border (`focused` while open,
  /// `disabled`), outline, lift, space and height, the range's colour and text style, its
  /// glyphs and its press.
  final MinimalStyle? dateRangePicker;

  /// `MinimalCarouselView`: the slides' frame (outline, border, background, lift,
  /// focus overlay), its height and each slide's inset.
  final MinimalStyle? carousel;

  /// `MinimalColorPicker`: the area's and the swatch's outline and border, the
  /// area's lift and height, space round the picker and the swatches' press.
  final MinimalStyle? colorPicker;

  /// `MinimalComposer`: the box's surface, border (`focused`, `disabled`), outline,
  /// lift and size, the draft's colour and text style, the voice seat's glyph.
  final MinimalStyle? composer;

  /// `MinimalComposerAction`: the send seat's surface, glyph colour and size, border,
  /// outline, lift, size and press (`disabled` with nothing to send).
  final MinimalStyle? composerAction;

  /// `MinimalFileUpload`: the zone's dash (`dragged` while a drag hovers,
  /// `disabled`), background, outline, lift, space and size, the title's colour and
  /// type, the upload glyph and the press.
  final MinimalStyle? fileUpload;

  /// `MinimalResizable`: the divider's line (colour and weight by `focused`,
  /// `pressed`, `hovered`) and its grip's surface, outline, lift, size and glyph.
  final MinimalStyle? resizable;

  /// `MinimalSwipeActions`: each revealed square's background, rule, overlay (by
  /// `pressed`, `focused`), word's colour and text style, glyph, space and least width.
  final MinimalStyle? swipeActions;

  /// `MinimalDismissible`: the background's colour and overlay, its word's colour and
  /// type, the trash glyph, its space and held-open width.
  final MinimalStyle? dismissible;

  List<MinimalStyle?> get _all => [
    primaryButton,
    secondaryButton,
    ghostButton,
    destructiveButton,
    iconButton,
    textField,
    chip,
    checkbox,
    radio,
    switchTheme,
    slider,
    segmentedButton,
    card,
    listSection,
    dialog,
    bottomSheet,
    sheet,
    menu,
    snackBar,
    command,
    avatar,
    badge,
    tooltip,
    banner,
    listTile,
    appBar,
    navigationBar,
    navigationRail,
    navigationDrawer,
    tabBar,
    select,
    tag,
    table,
    divider,
    breadcrumb,
    progress,
    spinner,
    skeleton,
    meter,
    disclosure,
    pagination,
    pageDots,
    stepProgress,
    tree,
    statusView,
    statusIcon,
    priorityIcon,
    statusBadge,
    link,
    iconTile,
    codeBlock,
    kbd,
    stat,
    sectionHeader,
    formSection,
    formRow,
    inputRow,
    searchField,
    numberField,
    descriptionList,
    property,
    propertyPill,
    metaRow,
    actionBar,
    filter,
    filterBar,
    counter,
    rating,
    actionSheet,
    barChart,
    sparkline,
    lineChart,
    areaChart,
    pieChart,
    heatmap,
    segmentBar,
    weekDots,
    timeline,
    activity,
    avatarGroup,
    paletteSwatch,
    media,
    datePicker,
    calendar,
    dateRangePicker,
    carousel,
    colorPicker,
    composer,
    composerAction,
    fileUpload,
    resizable,
    swipeActions,
    dismissible,
  ];

  static const List<String> _names = [
    'primaryButton',
    'secondaryButton',
    'ghostButton',
    'destructiveButton',
    'iconButton',
    'textField',
    'chip',
    'checkbox',
    'radio',
    'switchTheme',
    'slider',
    'segmentedButton',
    'card',
    'listSection',
    'dialog',
    'bottomSheet',
    'sheet',
    'menu',
    'snackBar',
    'command',
    'avatar',
    'badge',
    'tooltip',
    'banner',
    'listTile',
    'appBar',
    'navigationBar',
    'navigationRail',
    'navigationDrawer',
    'tabBar',
    'select',
    'tag',
    'table',
    'divider',
    'breadcrumb',
    'progress',
    'spinner',
    'skeleton',
    'meter',
    'disclosure',
    'pagination',
    'pageDots',
    'stepProgress',
    'tree',
    'statusView',
    'statusIcon',
    'priorityIcon',
    'statusBadge',
    'link',
    'iconTile',
    'codeBlock',
    'kbd',
    'stat',
    'sectionHeader',
    'formSection',
    'formRow',
    'inputRow',
    'searchField',
    'numberField',
    'descriptionList',
    'property',
    'propertyPill',
    'metaRow',
    'actionBar',
    'filter',
    'filterBar',
    'counter',
    'rating',
    'actionSheet',
    'barChart',
    'sparkline',
    'lineChart',
    'areaChart',
    'pieChart',
    'heatmap',
    'segmentBar',
    'weekDots',
    'timeline',
    'activity',
    'avatarGroup',
    'paletteSwatch',
    'media',
    'datePicker',
    'calendar',
    'dateRangePicker',
    'carousel',
    'colorPicker',
    'composer',
    'composerAction',
    'fileUpload',
    'resizable',
    'swipeActions',
    'dismissible',
  ];

  /// True when no component theme is set.
  bool get isEmpty => _all.every((s) => s == null);

  /// This with the named themes changed.
  MinimalComponentThemes copyWith({
    MinimalStyle? primaryButton,
    MinimalStyle? secondaryButton,
    MinimalStyle? ghostButton,
    MinimalStyle? destructiveButton,
    MinimalStyle? iconButton,
    MinimalStyle? textField,
    MinimalStyle? chip,
    MinimalStyle? checkbox,
    MinimalStyle? radio,
    MinimalStyle? switchTheme,
    MinimalStyle? slider,
    MinimalStyle? segmentedButton,
    MinimalStyle? card,
    MinimalStyle? listSection,
    MinimalStyle? dialog,
    MinimalStyle? bottomSheet,
    MinimalStyle? sheet,
    MinimalStyle? menu,
    MinimalStyle? snackBar,
    MinimalStyle? command,
    MinimalStyle? avatar,
    MinimalStyle? badge,
    MinimalStyle? tooltip,
    MinimalStyle? banner,
    MinimalStyle? listTile,
    MinimalStyle? appBar,
    MinimalStyle? navigationBar,
    MinimalStyle? navigationRail,
    MinimalStyle? navigationDrawer,
    MinimalStyle? tabBar,
    MinimalStyle? select,
    MinimalStyle? tag,
    MinimalStyle? table,
    MinimalStyle? divider,
    MinimalStyle? breadcrumb,
    MinimalStyle? progress,
    MinimalStyle? spinner,
    MinimalStyle? skeleton,
    MinimalStyle? meter,
    MinimalStyle? disclosure,
    MinimalStyle? pagination,
    MinimalStyle? pageDots,
    MinimalStyle? stepProgress,
    MinimalStyle? tree,
    MinimalStyle? statusView,
    MinimalStyle? statusIcon,
    MinimalStyle? priorityIcon,
    MinimalStyle? statusBadge,
    MinimalStyle? link,
    MinimalStyle? iconTile,
    MinimalStyle? codeBlock,
    MinimalStyle? kbd,
    MinimalStyle? stat,
    MinimalStyle? sectionHeader,
    MinimalStyle? formSection,
    MinimalStyle? formRow,
    MinimalStyle? inputRow,
    MinimalStyle? searchField,
    MinimalStyle? numberField,
    MinimalStyle? descriptionList,
    MinimalStyle? property,
    MinimalStyle? propertyPill,
    MinimalStyle? metaRow,
    MinimalStyle? actionBar,
    MinimalStyle? filter,
    MinimalStyle? filterBar,
    MinimalStyle? counter,
    MinimalStyle? rating,
    MinimalStyle? actionSheet,
    MinimalStyle? barChart,
    MinimalStyle? sparkline,
    MinimalStyle? lineChart,
    MinimalStyle? areaChart,
    MinimalStyle? pieChart,
    MinimalStyle? heatmap,
    MinimalStyle? segmentBar,
    MinimalStyle? weekDots,
    MinimalStyle? timeline,
    MinimalStyle? activity,
    MinimalStyle? avatarGroup,
    MinimalStyle? paletteSwatch,
    MinimalStyle? media,
    MinimalStyle? datePicker,
    MinimalStyle? calendar,
    MinimalStyle? dateRangePicker,
    MinimalStyle? carousel,
    MinimalStyle? colorPicker,
    MinimalStyle? composer,
    MinimalStyle? composerAction,
    MinimalStyle? fileUpload,
    MinimalStyle? resizable,
    MinimalStyle? swipeActions,
    MinimalStyle? dismissible,
  }) => MinimalComponentThemes(
    primaryButton: primaryButton ?? this.primaryButton,
    secondaryButton: secondaryButton ?? this.secondaryButton,
    ghostButton: ghostButton ?? this.ghostButton,
    destructiveButton: destructiveButton ?? this.destructiveButton,
    iconButton: iconButton ?? this.iconButton,
    textField: textField ?? this.textField,
    chip: chip ?? this.chip,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    slider: slider ?? this.slider,
    segmentedButton: segmentedButton ?? this.segmentedButton,
    card: card ?? this.card,
    listSection: listSection ?? this.listSection,
    dialog: dialog ?? this.dialog,
    bottomSheet: bottomSheet ?? this.bottomSheet,
    sheet: sheet ?? this.sheet,
    menu: menu ?? this.menu,
    snackBar: snackBar ?? this.snackBar,
    command: command ?? this.command,
    avatar: avatar ?? this.avatar,
    badge: badge ?? this.badge,
    tooltip: tooltip ?? this.tooltip,
    banner: banner ?? this.banner,
    listTile: listTile ?? this.listTile,
    appBar: appBar ?? this.appBar,
    navigationBar: navigationBar ?? this.navigationBar,
    navigationRail: navigationRail ?? this.navigationRail,
    navigationDrawer: navigationDrawer ?? this.navigationDrawer,
    tabBar: tabBar ?? this.tabBar,
    select: select ?? this.select,
    tag: tag ?? this.tag,
    table: table ?? this.table,
    divider: divider ?? this.divider,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    progress: progress ?? this.progress,
    spinner: spinner ?? this.spinner,
    skeleton: skeleton ?? this.skeleton,
    meter: meter ?? this.meter,
    disclosure: disclosure ?? this.disclosure,
    pagination: pagination ?? this.pagination,
    pageDots: pageDots ?? this.pageDots,
    stepProgress: stepProgress ?? this.stepProgress,
    tree: tree ?? this.tree,
    statusView: statusView ?? this.statusView,
    statusIcon: statusIcon ?? this.statusIcon,
    priorityIcon: priorityIcon ?? this.priorityIcon,
    statusBadge: statusBadge ?? this.statusBadge,
    link: link ?? this.link,
    iconTile: iconTile ?? this.iconTile,
    codeBlock: codeBlock ?? this.codeBlock,
    kbd: kbd ?? this.kbd,
    stat: stat ?? this.stat,
    sectionHeader: sectionHeader ?? this.sectionHeader,
    formSection: formSection ?? this.formSection,
    formRow: formRow ?? this.formRow,
    inputRow: inputRow ?? this.inputRow,
    searchField: searchField ?? this.searchField,
    numberField: numberField ?? this.numberField,
    descriptionList: descriptionList ?? this.descriptionList,
    property: property ?? this.property,
    propertyPill: propertyPill ?? this.propertyPill,
    metaRow: metaRow ?? this.metaRow,
    actionBar: actionBar ?? this.actionBar,
    filter: filter ?? this.filter,
    filterBar: filterBar ?? this.filterBar,
    counter: counter ?? this.counter,
    rating: rating ?? this.rating,
    actionSheet: actionSheet ?? this.actionSheet,
    barChart: barChart ?? this.barChart,
    sparkline: sparkline ?? this.sparkline,
    lineChart: lineChart ?? this.lineChart,
    areaChart: areaChart ?? this.areaChart,
    pieChart: pieChart ?? this.pieChart,
    heatmap: heatmap ?? this.heatmap,
    segmentBar: segmentBar ?? this.segmentBar,
    weekDots: weekDots ?? this.weekDots,
    timeline: timeline ?? this.timeline,
    activity: activity ?? this.activity,
    avatarGroup: avatarGroup ?? this.avatarGroup,
    paletteSwatch: paletteSwatch ?? this.paletteSwatch,
    media: media ?? this.media,
    datePicker: datePicker ?? this.datePicker,
    calendar: calendar ?? this.calendar,
    dateRangePicker: dateRangePicker ?? this.dateRangePicker,
    carousel: carousel ?? this.carousel,
    colorPicker: colorPicker ?? this.colorPicker,
    composer: composer ?? this.composer,
    composerAction: composerAction ?? this.composerAction,
    fileUpload: fileUpload ?? this.fileUpload,
    resizable: resizable ?? this.resizable,
    swipeActions: swipeActions ?? this.swipeActions,
    dismissible: dismissible ?? this.dismissible,
  );

  /// Between [a] and [b], theme by theme.
  static MinimalComponentThemes lerp(
    MinimalComponentThemes a,
    MinimalComponentThemes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    MinimalStyle? l(MinimalStyle? x, MinimalStyle? y) =>
        MinimalStyle.lerp(x, y, t);
    return MinimalComponentThemes(
      primaryButton: l(a.primaryButton, b.primaryButton),
      secondaryButton: l(a.secondaryButton, b.secondaryButton),
      ghostButton: l(a.ghostButton, b.ghostButton),
      destructiveButton: l(a.destructiveButton, b.destructiveButton),
      iconButton: l(a.iconButton, b.iconButton),
      textField: l(a.textField, b.textField),
      chip: l(a.chip, b.chip),
      checkbox: l(a.checkbox, b.checkbox),
      radio: l(a.radio, b.radio),
      switchTheme: l(a.switchTheme, b.switchTheme),
      slider: l(a.slider, b.slider),
      segmentedButton: l(a.segmentedButton, b.segmentedButton),
      card: l(a.card, b.card),
      listSection: l(a.listSection, b.listSection),
      dialog: l(a.dialog, b.dialog),
      bottomSheet: l(a.bottomSheet, b.bottomSheet),
      sheet: l(a.sheet, b.sheet),
      menu: l(a.menu, b.menu),
      snackBar: l(a.snackBar, b.snackBar),
      command: l(a.command, b.command),
      avatar: l(a.avatar, b.avatar),
      badge: l(a.badge, b.badge),
      tooltip: l(a.tooltip, b.tooltip),
      banner: l(a.banner, b.banner),
      listTile: l(a.listTile, b.listTile),
      appBar: l(a.appBar, b.appBar),
      navigationBar: l(a.navigationBar, b.navigationBar),
      navigationRail: l(a.navigationRail, b.navigationRail),
      navigationDrawer: l(a.navigationDrawer, b.navigationDrawer),
      tabBar: l(a.tabBar, b.tabBar),
      select: l(a.select, b.select),
      tag: l(a.tag, b.tag),
      table: l(a.table, b.table),
      divider: l(a.divider, b.divider),
      breadcrumb: l(a.breadcrumb, b.breadcrumb),
      progress: l(a.progress, b.progress),
      spinner: l(a.spinner, b.spinner),
      skeleton: l(a.skeleton, b.skeleton),
      meter: l(a.meter, b.meter),
      disclosure: l(a.disclosure, b.disclosure),
      pagination: l(a.pagination, b.pagination),
      pageDots: l(a.pageDots, b.pageDots),
      stepProgress: l(a.stepProgress, b.stepProgress),
      tree: l(a.tree, b.tree),
      statusView: l(a.statusView, b.statusView),
      statusIcon: l(a.statusIcon, b.statusIcon),
      priorityIcon: l(a.priorityIcon, b.priorityIcon),
      statusBadge: l(a.statusBadge, b.statusBadge),
      link: l(a.link, b.link),
      iconTile: l(a.iconTile, b.iconTile),
      codeBlock: l(a.codeBlock, b.codeBlock),
      kbd: l(a.kbd, b.kbd),
      stat: l(a.stat, b.stat),
      sectionHeader: l(a.sectionHeader, b.sectionHeader),
      formSection: l(a.formSection, b.formSection),
      formRow: l(a.formRow, b.formRow),
      inputRow: l(a.inputRow, b.inputRow),
      searchField: l(a.searchField, b.searchField),
      numberField: l(a.numberField, b.numberField),
      descriptionList: l(a.descriptionList, b.descriptionList),
      property: l(a.property, b.property),
      propertyPill: l(a.propertyPill, b.propertyPill),
      metaRow: l(a.metaRow, b.metaRow),
      actionBar: l(a.actionBar, b.actionBar),
      filter: l(a.filter, b.filter),
      filterBar: l(a.filterBar, b.filterBar),
      counter: l(a.counter, b.counter),
      rating: l(a.rating, b.rating),
      actionSheet: l(a.actionSheet, b.actionSheet),
      barChart: l(a.barChart, b.barChart),
      sparkline: l(a.sparkline, b.sparkline),
      lineChart: l(a.lineChart, b.lineChart),
      areaChart: l(a.areaChart, b.areaChart),
      pieChart: l(a.pieChart, b.pieChart),
      heatmap: l(a.heatmap, b.heatmap),
      segmentBar: l(a.segmentBar, b.segmentBar),
      weekDots: l(a.weekDots, b.weekDots),
      timeline: l(a.timeline, b.timeline),
      activity: l(a.activity, b.activity),
      avatarGroup: l(a.avatarGroup, b.avatarGroup),
      paletteSwatch: l(a.paletteSwatch, b.paletteSwatch),
      media: l(a.media, b.media),
      datePicker: l(a.datePicker, b.datePicker),
      calendar: l(a.calendar, b.calendar),
      dateRangePicker: l(a.dateRangePicker, b.dateRangePicker),
      carousel: l(a.carousel, b.carousel),
      colorPicker: l(a.colorPicker, b.colorPicker),
      composer: l(a.composer, b.composer),
      composerAction: l(a.composerAction, b.composerAction),
      fileUpload: l(a.fileUpload, b.fileUpload),
      resizable: l(a.resizable, b.resizable),
      swipeActions: l(a.swipeActions, b.swipeActions),
      dismissible: l(a.dismissible, b.dismissible),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimalComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < all.length; i++) {
      properties.add(
        DiagnosticsProperty<MinimalStyle>(
          _names[i],
          all[i],
          defaultValue: null,
        ),
      );
    }
  }
}
