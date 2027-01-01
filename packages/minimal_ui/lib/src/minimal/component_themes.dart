/// The style of a component, and the styles of all components in a theme.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The style of a component, as its `style:` or for all of a kind in [MinimalComponentThemes]. Each property can depend
/// on the state, and null leaves the default. A field with an error keeps its red border unless the style has one for
/// [WidgetState.error].
///
/// Components use `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `overlayColor`
/// and `tapTargetSize`. Where one differs, its `style` says so.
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

/// The styles of all components, one for each kind, as `ThemeData` has Material's. Pass them as
/// `MinimalThemeData.components`. A null one leaves the default, and a component's own `style:` wins.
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
  /// The given styles; the others are null.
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
    this.swap,
    this.animatedRows,
    this.arrivingText,
    this.followEnd,
    this.soundBars,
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
    this.confirm,
    this.mentions,
    this.imageViewer,
    this.board,
    this.dockView,
  });

  /// The style of every `MinimalButton` with `MinimalButtonVariant.primary`, the default variant.
  final MinimalStyle? primaryButton;

  /// The style of every `MinimalButton` with `MinimalButtonVariant.secondary`, and of a `MinimalButtonGroup`.
  final MinimalStyle? secondaryButton;

  /// The style of every `MinimalButton` with `MinimalButtonVariant.ghost`.
  final MinimalStyle? ghostButton;

  /// The style of every `MinimalButton` with `MinimalButtonVariant.destructive`.
  final MinimalStyle? destructiveButton;

  /// The style of every `MinimalIconButton`.
  final MinimalStyle? iconButton;

  /// The style of every field with a box, such as `MinimalTextField`, `MinimalTextArea` and `MinimalCombobox`. A
  /// select, a search field and a number field have their own.
  final MinimalStyle? textField;

  /// The style of every `MinimalChip`.
  final MinimalStyle? chip;

  /// The style of every `MinimalCheckbox`.
  final MinimalStyle? checkbox;

  /// The style of every `MinimalRadio`.
  final MinimalStyle? radio;

  /// The style of every `MinimalSwitch`.
  final MinimalStyle? switchTheme;

  /// The style of every `MinimalSlider` and `MinimalRangeSlider`.
  final MinimalStyle? slider;

  /// The style of every `MinimalSegmentedButton`.
  final MinimalStyle? segmentedButton;

  /// The style of every `MinimalCard`, and of a `MinimalListSection` below its own.
  final MinimalStyle? card;

  /// The style of every `MinimalListSection`.
  final MinimalStyle? listSection;

  /// The style of every `MinimalDialog`, and of the card of `MinimalCommand.show`.
  final MinimalStyle? dialog;

  /// The style of every `MinimalBottomSheet`, and of a `MinimalActionSheet` below its own.
  final MinimalStyle? bottomSheet;

  /// The style of every `MinimalSheet`.
  final MinimalStyle? sheet;

  /// The style of every `MinimalMenu`, and of the other cards that open beside a control, such as the list of a
  /// `MinimalCombobox` and a `MinimalPopover`.
  final MinimalStyle? menu;

  /// The style of every `MinimalSnackBar` and of the messages of `showMinimalSnackBar`.
  final MinimalStyle? snackBar;

  /// The style of every command in a `MinimalCommand`.
  final MinimalStyle? command;

  /// The style of every `MinimalAvatar`.
  final MinimalStyle? avatar;

  /// The style of every `MinimalBadge`.
  final MinimalStyle? badge;

  /// The style of every `MinimalTooltip`.
  final MinimalStyle? tooltip;

  /// The style of every `MinimalBanner`.
  final MinimalStyle? banner;

  /// The style of every `MinimalListTile`.
  final MinimalStyle? listTile;

  /// The style of every `MinimalAppBar`.
  final MinimalStyle? appBar;

  /// The style of every `MinimalNavigationBar`, also in a `MinimalAppShell`.
  final MinimalStyle? navigationBar;

  /// The style of every `MinimalNavigationRail`, also in a `MinimalAppShell`.
  final MinimalStyle? navigationRail;

  /// The style of every `MinimalNavigationDrawer`, also in a `MinimalAppShell`.
  final MinimalStyle? navigationDrawer;

  /// The style of every `MinimalTabBar`.
  final MinimalStyle? tabBar;

  /// The style of every `MinimalSelect`.
  final MinimalStyle? select;

  /// The style of every `MinimalTag`.
  final MinimalStyle? tag;

  /// The style of every `MinimalTable` and `MinimalDataTable`.
  final MinimalStyle? table;

  /// The style of every `MinimalDivider`.
  final MinimalStyle? divider;

  /// The style of every `MinimalBreadcrumb`.
  final MinimalStyle? breadcrumb;

  /// The style of every `MinimalLinearProgressIndicator`.
  final MinimalStyle? progress;

  /// The style of every `MinimalCircularProgressIndicator`.
  final MinimalStyle? spinner;

  /// The style of every `MinimalSkeleton`.
  final MinimalStyle? skeleton;

  /// The style of every `MinimalMeter`.
  final MinimalStyle? meter;

  /// The style of every `MinimalDisclosure`.
  final MinimalStyle? disclosure;

  /// The style of every `MinimalPagination`.
  final MinimalStyle? pagination;

  /// The style of every `MinimalPageDots`.
  final MinimalStyle? pageDots;

  /// The style of every `MinimalStepProgress`.
  final MinimalStyle? stepProgress;

  /// The style of every `MinimalTreeView`.
  final MinimalStyle? tree;

  /// The style of every `MinimalStatusView`, `MinimalLoadingState`, `MinimalErrorState` and `MinimalEmptyState`.
  final MinimalStyle? statusView;

  /// The style of every `MinimalStatusIcon`.
  final MinimalStyle? statusIcon;

  /// The style of every `MinimalPriorityIcon`.
  final MinimalStyle? priorityIcon;

  /// The style of every `MinimalStatusBadge`.
  final MinimalStyle? statusBadge;

  /// The style of every `MinimalLink`.
  final MinimalStyle? link;

  /// The style of every `MinimalIconTile`.
  final MinimalStyle? iconTile;

  /// The style of every `MinimalCodeBlock`.
  final MinimalStyle? codeBlock;

  /// The style of every `MinimalKbd`.
  final MinimalStyle? kbd;

  /// The style of every `MinimalStat`.
  final MinimalStyle? stat;

  /// The style of every `MinimalSectionHeader`.
  final MinimalStyle? sectionHeader;

  /// The style of every `MinimalFormSection`.
  final MinimalStyle? formSection;

  /// The style of every `MinimalFormRow`.
  final MinimalStyle? formRow;

  /// The style of every `MinimalInputRow`.
  final MinimalStyle? inputRow;

  /// The style of every `MinimalSearchField` and `MinimalSearchEntry`.
  final MinimalStyle? searchField;

  /// The style of every `MinimalNumberField`.
  final MinimalStyle? numberField;

  /// The style of every `MinimalDescriptionList`.
  final MinimalStyle? descriptionList;

  /// The style of every `MinimalProperty`.
  final MinimalStyle? property;

  /// The style of every `MinimalPropertyPill`.
  final MinimalStyle? propertyPill;

  /// The style of every `MinimalMetaRow`.
  final MinimalStyle? metaRow;

  /// The style of every `MinimalActionBar`.
  final MinimalStyle? actionBar;

  /// The style of every `MinimalFilter`.
  final MinimalStyle? filter;

  /// The style of every `MinimalFilterBar`.
  final MinimalStyle? filterBar;

  /// The style of every `MinimalCounter`.
  final MinimalStyle? counter;

  /// The style of every `MinimalSwap`.
  final MinimalStyle? swap;

  /// The style of every `MinimalAnimatedRows`.
  final MinimalStyle? animatedRows;

  /// The style of every `MinimalArrivingText`.
  final MinimalStyle? arrivingText;

  /// The style of every `MinimalFollowEnd`.
  final MinimalStyle? followEnd;

  /// The style of every `MinimalSoundBars`.
  final MinimalStyle? soundBars;

  /// The style of every `MinimalRating`.
  final MinimalStyle? rating;

  /// The style of every `MinimalActionSheet`, over [bottomSheet].
  final MinimalStyle? actionSheet;

  /// The style of every `MinimalBarChart`.
  final MinimalStyle? barChart;

  /// The style of every `MinimalSparkline`.
  final MinimalStyle? sparkline;

  /// The style of every `MinimalLineChart`.
  final MinimalStyle? lineChart;

  /// The style of every `MinimalAreaChart`.
  final MinimalStyle? areaChart;

  /// The style of every `MinimalPieChart`.
  final MinimalStyle? pieChart;

  /// The style of every `MinimalHeatmap`.
  final MinimalStyle? heatmap;

  /// The style of every `MinimalSegmentBar`.
  final MinimalStyle? segmentBar;

  /// The style of every `MinimalWeekDots`.
  final MinimalStyle? weekDots;

  /// The style of every `MinimalTimeline`.
  final MinimalStyle? timeline;

  /// The style of every `MinimalActivity`.
  final MinimalStyle? activity;

  /// The style of every `MinimalAvatarGroup`.
  final MinimalStyle? avatarGroup;

  /// The style of every `MinimalPaletteSwatch`.
  final MinimalStyle? paletteSwatch;

  /// The style of every `MinimalMedia` and `MinimalThumbnail`.
  final MinimalStyle? media;

  /// The style of every `MinimalDatePicker` and `MinimalTimePicker`.
  final MinimalStyle? datePicker;

  /// The style of every `MinimalCalendar`, and of the calendar of a `MinimalDatePicker` and a
  /// `MinimalDateRangePicker`.
  final MinimalStyle? calendar;

  /// The style of every `MinimalDateRangePicker` and `MinimalTimeRangePicker`.
  final MinimalStyle? dateRangePicker;

  /// The style of every `MinimalCarouselView`.
  final MinimalStyle? carousel;

  /// The style of every `MinimalColorPicker`.
  final MinimalStyle? colorPicker;

  /// The style of every `MinimalComposer`.
  final MinimalStyle? composer;

  /// The style of the send button of a `MinimalComposer`, a `MinimalComposerAction`.
  final MinimalStyle? composerAction;

  /// The style of every `MinimalFileUpload`.
  final MinimalStyle? fileUpload;

  /// The style of every `MinimalResizable`.
  final MinimalStyle? resizable;

  /// The style of every action in a `MinimalSwipeActions`.
  final MinimalStyle? swipeActions;

  /// The style of what is behind the row of a `MinimalDismissible`.
  final MinimalStyle? dismissible;

  /// The style of every `MinimalSlideToConfirm` and `MinimalHoldToConfirm`.
  final MinimalStyle? confirm;

  /// The style of every `MinimalMentions`, over [menu].
  final MinimalStyle? mentions;

  /// The style of `showMinimalImageViewer`. `side` is the line of its bars; `foregroundColor` and `textStyle` are the
  /// title's.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side` and `textStyle`.
  final MinimalStyle? imageViewer;

  /// The style of every card in a `MinimalBoard`.
  final MinimalStyle? board;

  /// The style of every tab in a `MinimalDockView`.
  final MinimalStyle? dockView;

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
    swap,
    animatedRows,
    arrivingText,
    followEnd,
    soundBars,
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
    confirm,
    mentions,
    imageViewer,
    board,
    dockView,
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
    'swap',
    'animatedRows',
    'arrivingText',
    'followEnd',
    'soundBars',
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
    'confirm',
    'mentions',
    'imageViewer',
    'board',
    'dockView',
  ];

  /// Whether no style is set.
  bool get isEmpty => _all.every((s) => s == null);

  /// A copy with the given styles replaced.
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
    MinimalStyle? swap,
    MinimalStyle? animatedRows,
    MinimalStyle? arrivingText,
    MinimalStyle? followEnd,
    MinimalStyle? soundBars,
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
    MinimalStyle? confirm,
    MinimalStyle? mentions,
    MinimalStyle? imageViewer,
    MinimalStyle? board,
    MinimalStyle? dockView,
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
    swap: swap ?? this.swap,
    animatedRows: animatedRows ?? this.animatedRows,
    arrivingText: arrivingText ?? this.arrivingText,
    followEnd: followEnd ?? this.followEnd,
    soundBars: soundBars ?? this.soundBars,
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
    confirm: confirm ?? this.confirm,
    mentions: mentions ?? this.mentions,
    imageViewer: imageViewer ?? this.imageViewer,
    board: board ?? this.board,
    dockView: dockView ?? this.dockView,
  );

  /// Between [a] and [b] at [t].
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
      swap: l(a.swap, b.swap),
      animatedRows: l(a.animatedRows, b.animatedRows),
      arrivingText: l(a.arrivingText, b.arrivingText),
      followEnd: l(a.followEnd, b.followEnd),
      soundBars: l(a.soundBars, b.soundBars),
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
      confirm: l(a.confirm, b.confirm),
      mentions: l(a.mentions, b.mentions),
      imageViewer: l(a.imageViewer, b.imageViewer),
      board: l(a.board, b.board),
      dockView: l(a.dockView, b.dockView),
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
