/// Every part's theme in one place: [StudioComponentThemes], which [StudioThemeData.components] carries and lerps.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart' show StudioDepth, StudioDecoration, StudioStyleFace;
import 'theme.dart';

/// Every part's style, as `ThemeData` holds Material's component themes: what [StudioThemeData.components] carries.
/// A part reads its own `style:` first, then its slot here, then the theme-wide settings (the signature options, the
/// shape scheme, the density, the typeface), then Studio's own default. A null slot, or one that resolves to null for
/// the part's states, falls through.
///
/// ```dart
/// StudioComponentThemes(button: StudioStyle(backgroundColor: WidgetStatePropertyAll(Color(0xFF3A3F45))))
/// ```
@immutable
class StudioComponentThemes with Diagnosticable {
  /// All empty: Studio's own throughout.
  const StudioComponentThemes({
    this.button,
    this.litButton,
    this.textButton,
    this.destructiveButton,
    this.iconButton,
    this.textField,
    this.select,
    this.checkbox,
    this.radio,
    this.switchTheme,
    this.segmentedButton,
    this.fader,
    this.knob,
    this.meter,
    this.listTile,
    this.sectionHeader,
    this.panel,
    this.display,
    this.appBar,
    this.tabBar,
    this.popover,
    this.tooltip,
    this.sideSheet,
    this.tag,
    this.dataTable,
    this.breadcrumb,
    this.menuBar,
    this.commandPalette,
    this.calendar,
    this.chip,
    this.rating,
    this.fileDrop,
    this.floatingKey,
    this.keyRow,
    this.toggleBank,
    this.link,
    this.kbd,
    this.navigationBar,
    this.navigationRail,
    this.sideNavigation,
    this.dialog,
    this.bottomSheet,
    this.toast,
    this.progressBar,
    this.lampRing,
    this.spinner,
    this.skeleton,
    this.statusView,
    this.banner,
    this.menu,
    this.listGroup,
    this.transportKey,
    this.chart,
    this.pagination,
    this.stepProgress,
    this.pageDots,
    this.disclosure,
    this.table,
    this.descriptionList,
    this.timeline,
    this.avatar,
    this.badge,
    this.media,
    this.wheelPicker,
    this.timePicker,
    this.colorPicker,
    this.codeField,
    this.stepper,
    this.formField,
    this.loadingState,
    this.errorState,
    this.lamp,
    this.readout,
    this.groove,
    this.legend,
    this.scrollArea,
    this.splitView,
    this.carousel,
    this.swipeRow,
    this.tree,
    this.paletteSwatch,
    this.menuRow,
    this.screen,
  });

  /// The style of [StudioButton]: a plain key.
  final StudioStyle? button;

  /// The style of [StudioButton.lit]: a lit key.
  final StudioStyle? litButton;

  /// The style of [StudioButton.text]: a capless key.
  final StudioStyle? textButton;

  /// The style of a key with `isDestructiveAction`.
  final StudioStyle? destructiveButton;

  /// The style of [StudioIconButton].
  final StudioStyle? iconButton;

  /// The style of [StudioTextField] and the fields built on its glass.
  final StudioStyle? textField;

  /// The style of [StudioSelect].
  final StudioStyle? select;

  /// The style of [StudioCheckbox].
  final StudioStyle? checkbox;

  /// The style of [StudioRadio].
  final StudioStyle? radio;

  /// The style of [StudioSwitch].
  final StudioStyle? switchTheme;

  /// The style of [StudioSegmentedButton].
  final StudioStyle? segmentedButton;

  /// The style of [StudioFader].
  final StudioStyle? fader;

  /// The style of [StudioKnob].
  final StudioStyle? knob;

  /// The style of [StudioMeter].
  final StudioStyle? meter;

  /// The style of [StudioListTile].
  final StudioStyle? listTile;

  /// The style of [StudioSectionHeader].
  final StudioStyle? sectionHeader;

  /// The style of [StudioPanel].
  final StudioStyle? panel;

  /// The style of [StudioDisplay].
  final StudioStyle? display;

  /// The style of [StudioAppBar].
  final StudioStyle? appBar;

  /// The style of [StudioTabBar].
  final StudioStyle? tabBar;

  /// The style of [StudioPopover].
  final StudioStyle? popover;

  /// The style of [StudioTooltip].
  final StudioStyle? tooltip;

  /// The style of a side sheet.
  final StudioStyle? sideSheet;

  /// The style of [StudioTag].
  final StudioStyle? tag;

  /// The style of [StudioDataTable].
  final StudioStyle? dataTable;

  /// The style of [StudioBreadcrumb].
  final StudioStyle? breadcrumb;

  /// The style of [StudioMenuBar].
  final StudioStyle? menuBar;

  /// The style of the command palette.
  final StudioStyle? commandPalette;

  /// The style of [StudioCalendar].
  final StudioStyle? calendar;

  /// The style of [StudioChip].
  final StudioStyle? chip;

  /// The style of [StudioRating].
  final StudioStyle? rating;

  /// The style of [StudioFileDrop].
  final StudioStyle? fileDrop;

  /// The style of [StudioFloatingKey].
  final StudioStyle? floatingKey;

  /// The style of [StudioKeyRow].
  final StudioStyle? keyRow;

  /// The style of [StudioToggleBank].
  final StudioStyle? toggleBank;

  /// The style of [StudioLink].
  final StudioStyle? link;

  /// The style of [StudioKbd].
  final StudioStyle? kbd;

  /// The style of [StudioNavigationBar].
  final StudioStyle? navigationBar;

  /// The style of [StudioNavigationRail].
  final StudioStyle? navigationRail;

  /// The style of [StudioSideNavigation].
  final StudioStyle? sideNavigation;

  /// The style of a dialog.
  final StudioStyle? dialog;

  /// The style of a bottom sheet.
  final StudioStyle? bottomSheet;

  /// The style of a toast.
  final StudioStyle? toast;

  /// The style of [StudioProgressBar].
  final StudioStyle? progressBar;

  /// The style of [StudioLampRing].
  final StudioStyle? lampRing;

  /// The style of [StudioSpinner].
  final StudioStyle? spinner;

  /// The style of [StudioSkeleton].
  final StudioStyle? skeleton;

  /// The style of [StudioStatusView].
  final StudioStyle? statusView;

  /// The style of [StudioBanner].
  final StudioStyle? banner;

  /// The style of [StudioMenu].
  final StudioStyle? menu;

  /// The style of [StudioListGroup].
  final StudioStyle? listGroup;

  /// The style of [StudioTransportKey].
  final StudioStyle? transportKey;

  /// The style of the charts ([StudioLineChart], [StudioAreaChart], [StudioBarChart], [StudioPieChart], [StudioSparkline]).
  final StudioStyle? chart;

  /// The style of [StudioPagination].
  final StudioStyle? pagination;

  /// The style of [StudioStepProgress].
  final StudioStyle? stepProgress;

  /// The style of [StudioPageDots].
  final StudioStyle? pageDots;

  /// The style of [StudioDisclosure].
  final StudioStyle? disclosure;

  /// The style of [StudioTable].
  final StudioStyle? table;

  /// The style of [StudioDescriptionList].
  final StudioStyle? descriptionList;

  /// The style of [StudioTimeline].
  final StudioStyle? timeline;

  /// The style of [StudioAvatar] and [StudioAvatarGroup].
  final StudioStyle? avatar;

  /// The style of [StudioBadge].
  final StudioStyle? badge;

  /// The style of [StudioMedia].
  final StudioStyle? media;

  /// The style of [StudioWheelPicker].
  final StudioStyle? wheelPicker;

  /// The style of [StudioTimePicker].
  final StudioStyle? timePicker;

  /// The style of [StudioColorPicker].
  final StudioStyle? colorPicker;

  /// The style of [StudioCodeField].
  final StudioStyle? codeField;

  /// The style of [StudioStepper].
  final StudioStyle? stepper;

  /// The style of [StudioFormField].
  final StudioStyle? formField;

  /// The style of [StudioLoadingState].
  final StudioStyle? loadingState;

  /// The style of [StudioErrorState].
  final StudioStyle? errorState;

  /// The style of [StudioLamp].
  final StudioStyle? lamp;

  /// The style of [StudioReadout].
  final StudioStyle? readout;

  /// The style of [StudioGroove].
  final StudioStyle? groove;

  /// The style of [StudioLegend].
  final StudioStyle? legend;

  /// The style of [StudioScrollArea].
  final StudioStyle? scrollArea;

  /// The style of [StudioSplitView].
  final StudioStyle? splitView;

  /// The style of [StudioCarousel].
  final StudioStyle? carousel;

  /// The style of [StudioSwipeRow].
  final StudioStyle? swipeRow;

  /// The style of [StudioTree].
  final StudioStyle? tree;

  /// The style of [StudioPaletteSwatch].
  final StudioStyle? paletteSwatch;

  /// The style of [StudioMenuRow] and [StudioMenuList].
  final StudioStyle? menuRow;

  /// The style of [StudioScreen] and [StudioScaffold]: the chassis behind a page.
  final StudioStyle? screen;

  /// A copy with the given slots replaced.
  StudioComponentThemes copyWith({
    StudioStyle? button,
    StudioStyle? litButton,
    StudioStyle? textButton,
    StudioStyle? destructiveButton,
    StudioStyle? iconButton,
    StudioStyle? textField,
    StudioStyle? select,
    StudioStyle? checkbox,
    StudioStyle? radio,
    StudioStyle? switchTheme,
    StudioStyle? segmentedButton,
    StudioStyle? fader,
    StudioStyle? knob,
    StudioStyle? meter,
    StudioStyle? listTile,
    StudioStyle? sectionHeader,
    StudioStyle? panel,
    StudioStyle? display,
    StudioStyle? appBar,
    StudioStyle? tabBar,
    StudioStyle? popover,
    StudioStyle? tooltip,
    StudioStyle? sideSheet,
    StudioStyle? tag,
    StudioStyle? dataTable,
    StudioStyle? breadcrumb,
    StudioStyle? menuBar,
    StudioStyle? commandPalette,
    StudioStyle? calendar,
    StudioStyle? chip,
    StudioStyle? rating,
    StudioStyle? fileDrop,
    StudioStyle? floatingKey,
    StudioStyle? keyRow,
    StudioStyle? toggleBank,
    StudioStyle? link,
    StudioStyle? kbd,
    StudioStyle? navigationBar,
    StudioStyle? navigationRail,
    StudioStyle? sideNavigation,
    StudioStyle? dialog,
    StudioStyle? bottomSheet,
    StudioStyle? toast,
    StudioStyle? progressBar,
    StudioStyle? lampRing,
    StudioStyle? spinner,
    StudioStyle? skeleton,
    StudioStyle? statusView,
    StudioStyle? banner,
    StudioStyle? menu,
    StudioStyle? listGroup,
    StudioStyle? transportKey,
    StudioStyle? chart,
    StudioStyle? pagination,
    StudioStyle? stepProgress,
    StudioStyle? pageDots,
    StudioStyle? disclosure,
    StudioStyle? table,
    StudioStyle? descriptionList,
    StudioStyle? timeline,
    StudioStyle? avatar,
    StudioStyle? badge,
    StudioStyle? media,
    StudioStyle? wheelPicker,
    StudioStyle? timePicker,
    StudioStyle? colorPicker,
    StudioStyle? codeField,
    StudioStyle? stepper,
    StudioStyle? formField,
    StudioStyle? loadingState,
    StudioStyle? errorState,
    StudioStyle? lamp,
    StudioStyle? readout,
    StudioStyle? groove,
    StudioStyle? legend,
    StudioStyle? scrollArea,
    StudioStyle? splitView,
    StudioStyle? carousel,
    StudioStyle? swipeRow,
    StudioStyle? tree,
    StudioStyle? paletteSwatch,
    StudioStyle? menuRow,
    StudioStyle? screen,
  }) => StudioComponentThemes(
    button: button ?? this.button,
    litButton: litButton ?? this.litButton,
    textButton: textButton ?? this.textButton,
    destructiveButton: destructiveButton ?? this.destructiveButton,
    iconButton: iconButton ?? this.iconButton,
    textField: textField ?? this.textField,
    select: select ?? this.select,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    segmentedButton: segmentedButton ?? this.segmentedButton,
    fader: fader ?? this.fader,
    knob: knob ?? this.knob,
    meter: meter ?? this.meter,
    listTile: listTile ?? this.listTile,
    sectionHeader: sectionHeader ?? this.sectionHeader,
    panel: panel ?? this.panel,
    display: display ?? this.display,
    appBar: appBar ?? this.appBar,
    tabBar: tabBar ?? this.tabBar,
    popover: popover ?? this.popover,
    tooltip: tooltip ?? this.tooltip,
    sideSheet: sideSheet ?? this.sideSheet,
    tag: tag ?? this.tag,
    dataTable: dataTable ?? this.dataTable,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    menuBar: menuBar ?? this.menuBar,
    commandPalette: commandPalette ?? this.commandPalette,
    calendar: calendar ?? this.calendar,
    chip: chip ?? this.chip,
    rating: rating ?? this.rating,
    fileDrop: fileDrop ?? this.fileDrop,
    floatingKey: floatingKey ?? this.floatingKey,
    keyRow: keyRow ?? this.keyRow,
    toggleBank: toggleBank ?? this.toggleBank,
    link: link ?? this.link,
    kbd: kbd ?? this.kbd,
    navigationBar: navigationBar ?? this.navigationBar,
    navigationRail: navigationRail ?? this.navigationRail,
    sideNavigation: sideNavigation ?? this.sideNavigation,
    dialog: dialog ?? this.dialog,
    bottomSheet: bottomSheet ?? this.bottomSheet,
    toast: toast ?? this.toast,
    progressBar: progressBar ?? this.progressBar,
    lampRing: lampRing ?? this.lampRing,
    spinner: spinner ?? this.spinner,
    skeleton: skeleton ?? this.skeleton,
    statusView: statusView ?? this.statusView,
    banner: banner ?? this.banner,
    menu: menu ?? this.menu,
    listGroup: listGroup ?? this.listGroup,
    transportKey: transportKey ?? this.transportKey,
    chart: chart ?? this.chart,
    pagination: pagination ?? this.pagination,
    stepProgress: stepProgress ?? this.stepProgress,
    pageDots: pageDots ?? this.pageDots,
    disclosure: disclosure ?? this.disclosure,
    table: table ?? this.table,
    descriptionList: descriptionList ?? this.descriptionList,
    timeline: timeline ?? this.timeline,
    avatar: avatar ?? this.avatar,
    badge: badge ?? this.badge,
    media: media ?? this.media,
    wheelPicker: wheelPicker ?? this.wheelPicker,
    timePicker: timePicker ?? this.timePicker,
    colorPicker: colorPicker ?? this.colorPicker,
    codeField: codeField ?? this.codeField,
    stepper: stepper ?? this.stepper,
    formField: formField ?? this.formField,
    loadingState: loadingState ?? this.loadingState,
    errorState: errorState ?? this.errorState,
    lamp: lamp ?? this.lamp,
    readout: readout ?? this.readout,
    groove: groove ?? this.groove,
    legend: legend ?? this.legend,
    scrollArea: scrollArea ?? this.scrollArea,
    splitView: splitView ?? this.splitView,
    carousel: carousel ?? this.carousel,
    swipeRow: swipeRow ?? this.swipeRow,
    tree: tree ?? this.tree,
    paletteSwatch: paletteSwatch ?? this.paletteSwatch,
    menuRow: menuRow ?? this.menuRow,
    screen: screen ?? this.screen,
  );

  /// [other]'s slots over these: a slot [other] sets replaces this one's whole, as `ButtonStyle.merge` keeps a slot.
  StudioComponentThemes merge(StudioComponentThemes? other) {
    if (other == null) return this;
    return StudioComponentThemes(
      button: other.button ?? button,
      litButton: other.litButton ?? litButton,
      textButton: other.textButton ?? textButton,
      destructiveButton: other.destructiveButton ?? destructiveButton,
      iconButton: other.iconButton ?? iconButton,
      textField: other.textField ?? textField,
      select: other.select ?? select,
      checkbox: other.checkbox ?? checkbox,
      radio: other.radio ?? radio,
      switchTheme: other.switchTheme ?? switchTheme,
      segmentedButton: other.segmentedButton ?? segmentedButton,
      fader: other.fader ?? fader,
      knob: other.knob ?? knob,
      meter: other.meter ?? meter,
      listTile: other.listTile ?? listTile,
      sectionHeader: other.sectionHeader ?? sectionHeader,
      panel: other.panel ?? panel,
      display: other.display ?? display,
      appBar: other.appBar ?? appBar,
      tabBar: other.tabBar ?? tabBar,
      popover: other.popover ?? popover,
      tooltip: other.tooltip ?? tooltip,
      sideSheet: other.sideSheet ?? sideSheet,
      tag: other.tag ?? tag,
      dataTable: other.dataTable ?? dataTable,
      breadcrumb: other.breadcrumb ?? breadcrumb,
      menuBar: other.menuBar ?? menuBar,
      commandPalette: other.commandPalette ?? commandPalette,
      calendar: other.calendar ?? calendar,
      chip: other.chip ?? chip,
      rating: other.rating ?? rating,
      fileDrop: other.fileDrop ?? fileDrop,
      floatingKey: other.floatingKey ?? floatingKey,
      keyRow: other.keyRow ?? keyRow,
      toggleBank: other.toggleBank ?? toggleBank,
      link: other.link ?? link,
      kbd: other.kbd ?? kbd,
      navigationBar: other.navigationBar ?? navigationBar,
      navigationRail: other.navigationRail ?? navigationRail,
      sideNavigation: other.sideNavigation ?? sideNavigation,
      dialog: other.dialog ?? dialog,
      bottomSheet: other.bottomSheet ?? bottomSheet,
      toast: other.toast ?? toast,
      progressBar: other.progressBar ?? progressBar,
      lampRing: other.lampRing ?? lampRing,
      spinner: other.spinner ?? spinner,
      skeleton: other.skeleton ?? skeleton,
      statusView: other.statusView ?? statusView,
      banner: other.banner ?? banner,
      menu: other.menu ?? menu,
      listGroup: other.listGroup ?? listGroup,
      transportKey: other.transportKey ?? transportKey,
      chart: other.chart ?? chart,
      pagination: other.pagination ?? pagination,
      stepProgress: other.stepProgress ?? stepProgress,
      pageDots: other.pageDots ?? pageDots,
      disclosure: other.disclosure ?? disclosure,
      table: other.table ?? table,
      descriptionList: other.descriptionList ?? descriptionList,
      timeline: other.timeline ?? timeline,
      avatar: other.avatar ?? avatar,
      badge: other.badge ?? badge,
      media: other.media ?? media,
      wheelPicker: other.wheelPicker ?? wheelPicker,
      timePicker: other.timePicker ?? timePicker,
      colorPicker: other.colorPicker ?? colorPicker,
      codeField: other.codeField ?? codeField,
      stepper: other.stepper ?? stepper,
      formField: other.formField ?? formField,
      loadingState: other.loadingState ?? loadingState,
      errorState: other.errorState ?? errorState,
      lamp: other.lamp ?? lamp,
      readout: other.readout ?? readout,
      groove: other.groove ?? groove,
      legend: other.legend ?? legend,
      scrollArea: other.scrollArea ?? scrollArea,
      splitView: other.splitView ?? splitView,
      carousel: other.carousel ?? carousel,
      swipeRow: other.swipeRow ?? swipeRow,
      tree: other.tree ?? tree,
      paletteSwatch: other.paletteSwatch ?? paletteSwatch,
      menuRow: other.menuRow ?? menuRow,
      screen: other.screen ?? screen,
    );
  }

  /// Each slot between [a] and [b] at [t].
  static StudioComponentThemes lerp(
    StudioComponentThemes a,
    StudioComponentThemes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    StudioStyle? s(StudioStyle? x, StudioStyle? y) => StudioStyle.lerp(x, y, t);
    return StudioComponentThemes(
      button: s(a.button, b.button),
      litButton: s(a.litButton, b.litButton),
      textButton: s(a.textButton, b.textButton),
      destructiveButton: s(a.destructiveButton, b.destructiveButton),
      iconButton: s(a.iconButton, b.iconButton),
      textField: s(a.textField, b.textField),
      select: s(a.select, b.select),
      checkbox: s(a.checkbox, b.checkbox),
      radio: s(a.radio, b.radio),
      switchTheme: s(a.switchTheme, b.switchTheme),
      segmentedButton: s(a.segmentedButton, b.segmentedButton),
      fader: s(a.fader, b.fader),
      knob: s(a.knob, b.knob),
      meter: s(a.meter, b.meter),
      listTile: s(a.listTile, b.listTile),
      sectionHeader: s(a.sectionHeader, b.sectionHeader),
      panel: s(a.panel, b.panel),
      display: s(a.display, b.display),
      appBar: s(a.appBar, b.appBar),
      tabBar: s(a.tabBar, b.tabBar),
      popover: s(a.popover, b.popover),
      tooltip: s(a.tooltip, b.tooltip),
      sideSheet: s(a.sideSheet, b.sideSheet),
      tag: s(a.tag, b.tag),
      dataTable: s(a.dataTable, b.dataTable),
      breadcrumb: s(a.breadcrumb, b.breadcrumb),
      menuBar: s(a.menuBar, b.menuBar),
      commandPalette: s(a.commandPalette, b.commandPalette),
      calendar: s(a.calendar, b.calendar),
      chip: s(a.chip, b.chip),
      rating: s(a.rating, b.rating),
      fileDrop: s(a.fileDrop, b.fileDrop),
      floatingKey: s(a.floatingKey, b.floatingKey),
      keyRow: s(a.keyRow, b.keyRow),
      toggleBank: s(a.toggleBank, b.toggleBank),
      link: s(a.link, b.link),
      kbd: s(a.kbd, b.kbd),
      navigationBar: s(a.navigationBar, b.navigationBar),
      navigationRail: s(a.navigationRail, b.navigationRail),
      sideNavigation: s(a.sideNavigation, b.sideNavigation),
      dialog: s(a.dialog, b.dialog),
      bottomSheet: s(a.bottomSheet, b.bottomSheet),
      toast: s(a.toast, b.toast),
      progressBar: s(a.progressBar, b.progressBar),
      lampRing: s(a.lampRing, b.lampRing),
      spinner: s(a.spinner, b.spinner),
      skeleton: s(a.skeleton, b.skeleton),
      statusView: s(a.statusView, b.statusView),
      banner: s(a.banner, b.banner),
      menu: s(a.menu, b.menu),
      listGroup: s(a.listGroup, b.listGroup),
      transportKey: s(a.transportKey, b.transportKey),
      chart: s(a.chart, b.chart),
      pagination: s(a.pagination, b.pagination),
      stepProgress: s(a.stepProgress, b.stepProgress),
      pageDots: s(a.pageDots, b.pageDots),
      disclosure: s(a.disclosure, b.disclosure),
      table: s(a.table, b.table),
      descriptionList: s(a.descriptionList, b.descriptionList),
      timeline: s(a.timeline, b.timeline),
      avatar: s(a.avatar, b.avatar),
      badge: s(a.badge, b.badge),
      media: s(a.media, b.media),
      wheelPicker: s(a.wheelPicker, b.wheelPicker),
      timePicker: s(a.timePicker, b.timePicker),
      colorPicker: s(a.colorPicker, b.colorPicker),
      codeField: s(a.codeField, b.codeField),
      stepper: s(a.stepper, b.stepper),
      formField: s(a.formField, b.formField),
      loadingState: s(a.loadingState, b.loadingState),
      errorState: s(a.errorState, b.errorState),
      lamp: s(a.lamp, b.lamp),
      readout: s(a.readout, b.readout),
      groove: s(a.groove, b.groove),
      legend: s(a.legend, b.legend),
      scrollArea: s(a.scrollArea, b.scrollArea),
      splitView: s(a.splitView, b.splitView),
      carousel: s(a.carousel, b.carousel),
      swipeRow: s(a.swipeRow, b.swipeRow),
      tree: s(a.tree, b.tree),
      paletteSwatch: s(a.paletteSwatch, b.paletteSwatch),
      menuRow: s(a.menuRow, b.menuRow),
      screen: s(a.screen, b.screen),
    );
  }

  List<Object?> get _all => [
    button,
    litButton,
    textButton,
    destructiveButton,
    iconButton,
    textField,
    select,
    checkbox,
    radio,
    switchTheme,
    segmentedButton,
    fader,
    knob,
    meter,
    listTile,
    sectionHeader,
    panel,
    display,
    appBar,
    tabBar,
    popover,
    tooltip,
    sideSheet,
    tag,
    dataTable,
    breadcrumb,
    menuBar,
    commandPalette,
    calendar,
    chip,
    rating,
    fileDrop,
    floatingKey,
    keyRow,
    toggleBank,
    link,
    kbd,
    navigationBar,
    navigationRail,
    sideNavigation,
    dialog,
    bottomSheet,
    toast,
    progressBar,
    lampRing,
    spinner,
    skeleton,
    statusView,
    banner,
    menu,
    listGroup,
    transportKey,
    chart,
    pagination,
    stepProgress,
    pageDots,
    disclosure,
    table,
    descriptionList,
    timeline,
    avatar,
    badge,
    media,
    wheelPicker,
    timePicker,
    colorPicker,
    codeField,
    stepper,
    formField,
    loadingState,
    errorState,
    lamp,
    readout,
    groove,
    legend,
    scrollArea,
    splitView,
    carousel,
    swipeRow,
    tree,
    paletteSwatch,
    menuRow,
    screen,
  ];

  @override
  bool operator ==(Object other) =>
      other is StudioComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, style) in [
      ('button', button),
      ('litButton', litButton),
      ('textButton', textButton),
      ('destructiveButton', destructiveButton),
      ('iconButton', iconButton),
      ('textField', textField),
      ('select', select),
      ('checkbox', checkbox),
      ('radio', radio),
      ('switchTheme', switchTheme),
      ('segmentedButton', segmentedButton),
      ('fader', fader),
      ('knob', knob),
      ('meter', meter),
      ('listTile', listTile),
      ('sectionHeader', sectionHeader),
      ('panel', panel),
      ('display', display),
      ('appBar', appBar),
      ('tabBar', tabBar),
      ('popover', popover),
      ('tooltip', tooltip),
      ('sideSheet', sideSheet),
      ('tag', tag),
      ('dataTable', dataTable),
      ('breadcrumb', breadcrumb),
      ('menuBar', menuBar),
      ('commandPalette', commandPalette),
      ('calendar', calendar),
      ('chip', chip),
      ('rating', rating),
      ('fileDrop', fileDrop),
      ('floatingKey', floatingKey),
      ('keyRow', keyRow),
      ('toggleBank', toggleBank),
      ('link', link),
      ('kbd', kbd),
      ('navigationBar', navigationBar),
      ('navigationRail', navigationRail),
      ('sideNavigation', sideNavigation),
      ('dialog', dialog),
      ('bottomSheet', bottomSheet),
      ('toast', toast),
      ('progressBar', progressBar),
      ('lampRing', lampRing),
      ('spinner', spinner),
      ('skeleton', skeleton),
      ('statusView', statusView),
      ('banner', banner),
      ('menu', menu),
      ('listGroup', listGroup),
      ('transportKey', transportKey),
      ('chart', chart),
      ('pagination', pagination),
      ('stepProgress', stepProgress),
      ('pageDots', pageDots),
      ('disclosure', disclosure),
      ('table', table),
      ('descriptionList', descriptionList),
      ('timeline', timeline),
      ('avatar', avatar),
      ('badge', badge),
      ('media', media),
      ('wheelPicker', wheelPicker),
      ('timePicker', timePicker),
      ('colorPicker', colorPicker),
      ('codeField', codeField),
      ('stepper', stepper),
      ('formField', formField),
      ('loadingState', loadingState),
      ('errorState', errorState),
      ('lamp', lamp),
      ('readout', readout),
      ('groove', groove),
      ('legend', legend),
      ('scrollArea', scrollArea),
      ('splitView', splitView),
      ('carousel', carousel),
      ('swipeRow', swipeRow),
      ('tree', tree),
      ('paletteSwatch', paletteSwatch),
      ('menuRow', menuRow),
      ('screen', screen),
    ]) {
      properties.add(
        DiagnosticsProperty<StudioStyle>(name, style, defaultValue: null),
      );
    }
  }
}

/// Puts [style] over [component] on [child], for a part Studio draws whole (a lamp ring, a chart, a timeline): the
/// `foreground` and `textStyle` reach its text, `iconColor` (else `foreground`) and `iconSize` its glyphs,
/// `alignment` places it, `padding` and the sizes (`minimumSize`, `maximumSize`, `fixedSize`) make its box, a
/// `fill` or `shadows` (with `side`, or `edge` at 1, round `shape`, else `borderRadius`, else `corners` in the
/// theme's scale) is laid behind it, the
/// builders draw under and round it, and `mouseCursor` stands over it. With neither layer, [child] is returned as it
/// is.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `shadows`,
/// `backgroundBuilder` and `foregroundBuilder`.
///
/// ```dart
/// studioPartStyled(context, style: style, component: StudioTheme.of(context).components.timeline, child: timeline)
/// ```
Widget studioPartStyled(
  BuildContext context, {
  StudioStyle? style,
  StudioStyle? component,
  Set<WidgetState> states = const {},
  required Widget child,
}) {
  if (style == null && component == null) return child;
  final layered = RawStyleOf([style, component], states);
  var out = child;
  final foreground = layered.foregroundBuilder;
  if (foreground != null) out = foreground(context, states, out);
  final ink = layered.foregroundColor;
  final text = layered.textStyle;
  if (ink != null || text != null) {
    out = DefaultTextStyle.merge(
      style: (text ?? const TextStyle()).copyWith(color: ink),
      child: out,
    );
  }
  final glyphs = layered.iconColor ?? ink;
  if (glyphs != null || layered.iconSize != null) {
    out = IconTheme.merge(
      data: IconThemeData(color: glyphs, size: layered.iconSize),
      child: out,
    );
  }
  final alignment = layered.alignment;
  if (alignment != null) {
    out = Align(
      alignment: alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: out,
    );
  }
  final padding = layered.padding(Directionality.of(context));
  if (padding != null) out = Padding(padding: padding, child: out);
  final background = layered.backgroundBuilder;
  if (background != null) out = background(context, states, out);
  final fill = layered.backgroundColor;
  final shadows = layered.shadows;
  final side =
      layered.side ??
      (layered.sideColor == null
          ? null
          : BorderSide(color: layered.sideColor!));
  if (fill != null || side != null || shadows != null) {
    final theme = StudioTheme.of(context);
    final corners = layered.corners;
    final shape =
        layered.shape ??
        RoundedRectangleBorder(
          borderRadius:
              layered.borderRadius ??
              (corners == null
                  ? BorderRadius.circular(theme.radiusSmall)
                  : studioCornerRadii(theme, corners, theme.radiusSmall)),
        );
    out = DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shadows: shadows,
        shape: side == null ? shape : shape.copyWith(side: side),
      ),
      child: out,
    );
  }
  if (layered.minimumSize != null ||
      layered.maximumSize != null ||
      layered.fixedSize != null) {
    out = ConstrainedBox(constraints: layered.box(Size.zero), child: out);
  }
  final cursor = layered.mouseCursor;
  if (cursor != null) out = MouseRegion(cursor: cursor, child: out);
  return out;
}

/// The same as [studioMinTapTargetSize].
@Deprecated(
  'Use studioMinTapTargetSize. This was deprecated in studio_ui 4.1.0.',
)
Size? studioTapFloor(BuildContext context, Size? asked) =>
    studioMinTapTargetSize(context, asked);

/// The least tap target a part takes when its style asks for [asked] (`tapTargetSize`): the minimum for what reaches
/// the controls ([RawTapTargets.sizeOn]) raised to [asked] on either side, never lowered under it. Null when nothing
/// is asked, so the part keeps the minimum.
///
/// ```dart
/// studioMinTapTargetSize(context, const Size(48, 48))
/// ```
Size? studioMinTapTargetSize(BuildContext context, Size? asked) {
  if (asked == null) return null;
  final floor = RawTapTargets.of(context).sizeOn();
  return Size(
    math.max(floor.width, asked.width),
    math.max(floor.height, asked.height),
  );
}

/// [corners] drawn in [theme]'s corner scale ([StudioThemeData.shapeScheme]), start and end as the part reads them; a
/// corner [corners] leaves null stands at [own].
///
/// ```dart
/// studioCornerRadii(StudioTheme.of(context), const RawCorners.all(RawCorner.large), 6)
/// ```
BorderRadiusDirectional studioCornerRadii(
  StudioThemeData theme,
  RawCorners corners,
  double own,
) =>
    StudioDecoration(
          fill: const Color(0x00000000),
          fillLow: const Color(0x00000000),
          depth: StudioDepth.level,
          radius: own,
          corners: corners,
        ).resolveCorners(theme).borderRadius!
        as BorderRadiusDirectional;
