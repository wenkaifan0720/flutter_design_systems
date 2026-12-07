/// Every part's theme in one place: [TermComponentThemes], which [TermThemeData.components] carries and lerps.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'style.dart';
import 'theme.dart';

/// Every part's style, as `ThemeData` holds Material's component themes: what [TermThemeData.components] carries.
/// A part reads its own `style:` first, then its slot here, then the theme-wide settings (the grid, the font, the
/// palette's roles), then Terminal's own. A null slot, or one that resolves to null for the part's states, falls
/// through.
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(
///   components: const TermComponentThemes(
///     button: TermStyle(foregroundColor: WidgetStatePropertyAll(Color(0xFFE3C46F))),
///   ),
/// );
/// ```
@immutable
class TermComponentThemes with Diagnosticable {
  /// All empty: Terminal's own throughout.
  const TermComponentThemes({
    this.button,
    this.filledButton,
    this.destructiveButton,
    this.iconButton,
    this.link,
    this.toggleGroup,
    this.splitButton,
    this.chip,
    this.tag,
    this.badge,
    this.key,
    this.textField,
    this.select,
    this.checkbox,
    this.radio,
    this.switchTheme,
    this.slider,
    this.rating,
    this.otpField,
    this.calendar,
    this.colorPicker,
    this.topBar,
    this.tabBar,
    this.navigationBar,
    this.sideBar,
    this.statusLine,
    this.breadcrumb,
    this.pagination,
    this.steps,
    this.menuBar,
    this.pane,
    this.listTile,
    this.sectionHeader,
    this.disclosure,
    this.table,
    this.tree,
    this.timeline,
    this.avatar,
    this.divider,
    this.scrollbar,
    this.splitView,
    this.descriptionList,
    this.emptyState,
    this.media,
    this.menu,
    this.dialog,
    this.sheet,
    this.popover,
    this.tooltip,
    this.buttonGroup,
    this.caret,
    this.contextMenu,
    this.toast,
    this.banner,
    this.progress,
    this.spinner,
    this.meter,
    this.skeleton,
    this.chart,
  });

  /// The style of [TermButton] (bracketed), under each one's own `style:`. Reads fill (the press), foreground, edge (the brackets), textStyle.
  final TermStyle? button;

  /// The style of [TermButton.filled], the screen's primary action, under each one's own `style:`. Reads fill, foreground, edge, textStyle.
  final TermStyle? filledButton;

  /// The style of either button with `isDestructiveAction`, over its kind's slot, under each one's own `style:`. Reads fill, foreground, edge, textStyle.
  final TermStyle? destructiveButton;

  /// The style of [TermIconButton], and the steppers of a [TermNumberField], under each one's own `style:`. Reads fill, foreground, edge, textStyle.
  final TermStyle? iconButton;

  /// The style of [TermLink], under each one's own `style:`. Reads fill (focus and press), foreground.
  final TermStyle? link;

  /// The style of [TermToggleGroup], under each one's own `style:`. Reads fill (the chosen cells), foreground, edge (the brackets).
  final TermStyle? toggleGroup;

  /// The style of [TermSplitButton]'s two halves, under each one's own `style:`. Reads fill, foreground, edge, textStyle.
  final TermStyle? splitButton;

  /// The style of [TermChip], under each one's own `style:`. Reads fill (chosen), foreground, edge (the round brackets).
  final TermStyle? chip;

  /// The style of [TermTag], and a [TermTagInput]'s tags, under each one's own `style:`. Reads fill (the background), foreground.
  final TermStyle? tag;

  /// The style of [TermBadge], under each one's own `style:`. Reads fill (the block), foreground.
  final TermStyle? badge;

  /// The style of [TermKey], under each one's own `style:`. Reads foreground, edge.
  final TermStyle? key;

  /// The style of [TermTextField], the fields of [TermPasswordField], [TermCombobox], [TermTagInput] and [TermTimeField], and [TermFileField]'s frame, under each one's own `style:`. Reads edge (the frame), foreground (the text typed), textStyle.
  final TermStyle? textField;

  /// The style of [TermSelect], and the fields of [TermDatePicker] and [TermDateRangePicker], under each one's own `style:`. Reads edge, foreground, textStyle.
  final TermStyle? select;

  /// The style of [TermCheckbox], under each one's own `style:`. Reads fill (the mark), foreground (the label), edge (the brackets).
  final TermStyle? checkbox;

  /// The style of [TermRadio], under each one's own `style:`. Reads fill, foreground, edge.
  final TermStyle? radio;

  /// The style of [TermSwitch], under each one's own `style:`. Reads fill (the on side), foreground, edge.
  final TermStyle? switchTheme;

  /// The style of [TermSlider] and [TermRangeSlider], under each one's own `style:`. Reads fill (the heavy part), foreground (the block), edge (the rule).
  final TermStyle? slider;

  /// The style of [TermRating], under each one's own `style:`. Reads fill (the marks given), foreground (the marks left), edge (the focus brackets).
  final TermStyle? rating;

  /// The style of [TermOtpField], under each one's own `style:`. Reads foreground (the characters), edge (the brackets).
  final TermStyle? otpField;

  /// The style of [TermCalendar], and the calendars of the date pickers, under each one's own `style:`. Reads fill (a chosen day), foreground (the days), edge (the keyboard's day).
  final TermStyle? calendar;

  /// The style of [TermColorPicker], under each one's own `style:`. Reads edge (the frames and the ring), foreground (the hex).
  final TermStyle? colorPicker;

  /// The style of [TermTopBar], under each one's own `style:`. Reads fill (the background), foreground (the title), edge (the rule under it).
  final TermStyle? topBar;

  /// The style of [TermTabBar], under each one's own `style:`. Reads fill (the current tab), foreground, edge.
  final TermStyle? tabBar;

  /// The style of [TermNavigationBar], under each one's own `style:`. Reads fill (the current item), foreground, edge (the rule over it).
  final TermStyle? navigationBar;

  /// The style of [TermSideBar] and [TermNavigationRail], under each one's own `style:`. Reads fill (the current item), foreground, edge (the rule beside it).
  final TermStyle? sideBar;

  /// The style of [TermStatusLine], under each one's own `style:`. Reads fill (the background), foreground.
  final TermStyle? statusLine;

  /// The style of [TermBreadcrumb], under each one's own `style:`. Reads foreground (the path), edge (the separators).
  final TermStyle? breadcrumb;

  /// The style of [TermPagination] and [TermPageDots], under each one's own `style:`. Reads fill (the current page), foreground.
  final TermStyle? pagination;

  /// The style of [TermSteps], under each one's own `style:`. Reads fill (the current step's mark), foreground, edge (the rule between).
  final TermStyle? steps;

  /// The style of [TermMenuBar]'s titles, under each one's own `style:`. Reads fill (an open title), foreground.
  final TermStyle? menuBar;

  /// The style of [TermPane], and every part drawn in one, under each one's own `style:`. Reads fill (the background), foreground (the title), edge (the box lines).
  final TermStyle? pane;

  /// The style of [TermListTile], and [TermReorderableList]'s rows, under each one's own `style:`. Reads fill (selected, pressed), foreground, edge.
  final TermStyle? listTile;

  /// The style of [TermSectionHeader], under each one's own `style:`. Reads foreground, edge (the rule).
  final TermStyle? sectionHeader;

  /// The style of [TermDisclosure], under each one's own `style:`. Reads foreground (the title), edge (the marker).
  final TermStyle? disclosure;

  /// The style of [TermTable] and [TermDataTable], under each one's own `style:`. Reads fill (a selected row), foreground, edge (the rules).
  final TermStyle? table;

  /// The style of [TermTree], under each one's own `style:`. Reads fill (the keyboard's row), foreground, edge (the guides).
  final TermStyle? tree;

  /// The style of [TermTimeline], under each one's own `style:`. Reads foreground, edge (the line and its marks).
  final TermStyle? timeline;

  /// The style of [TermAvatar] and [TermAvatarGroup], under each one's own `style:`. Reads fill (the block), foreground (the initials).
  final TermStyle? avatar;

  /// The style of [TermDivider], under each one's own `style:`. Reads edge (the rule), foreground (its label).
  final TermStyle? divider;

  /// The style of [TermScrollArea]'s bar, under each one's own `style:`. Reads fill (the thumb), edge (the track).
  final TermStyle? scrollbar;

  /// The style of [TermSplitView]'s divider, under each one's own `style:`. Reads edge (the rule), fill (the grip while held).
  final TermStyle? splitView;

  /// The style of [TermDescriptionList], under each one's own `style:`. Reads foreground (the values), edge (the leaders).
  final TermStyle? descriptionList;

  /// The style of [TermEmptyState] and [TermStatusView], under each one's own `style:`. Reads foreground (the title), edge (the glyph).
  final TermStyle? emptyState;

  /// The style of [TermMedia], under each one's own `style:`. Reads fill (the shade before it loads), edge (the frame), foreground (the alt text).
  final TermStyle? media;

  /// The style of every menu's rows: [TermSelect]'s, [TermSplitButton]'s, [TermCombobox]'s, [TermMenu]'s, [TermMenuBar]'s, [TermActionSheet]'s and [TermCommandPalette]'s, under each one's own `style:`. Reads fill (the highlighted row), foreground.
  final TermStyle? menu;

  /// The style of [TermDialog] and [TermConfirmDialog], under each one's own `style:`. Reads fill (the background), foreground (the title), edge (the box lines).
  final TermStyle? dialog;

  /// The style of [TermSheet], [TermSideSheet] and [TermActionSheet], under each one's own `style:`. Reads fill, foreground, edge.
  final TermStyle? sheet;

  /// The style of [TermPopover] and [TermHoverCard], under each one's own `style:`. Reads fill, foreground, edge.
  final TermStyle? popover;

  /// The style of [TermTooltip], under each one's own `style:`. Reads fill (the background), foreground.
  final TermStyle? tooltip;

  /// The style of [TermButtonGroup], under its own `style:`: a frame round
  /// the buttons and the space inside it.
  final TermStyle? buttonGroup;

  /// The style of [TermCaret], under its own `style:`: its text colour, size and
  /// a block's outline.
  final TermStyle? caret;

  /// The style of [TermContextMenu], under its own `style:` and over
  /// [menu]: its rows and its raised pane.
  final TermStyle? contextMenu;

  /// The style of [TermToast], under each one's own `style:`. Reads fill, foreground, edge.
  final TermStyle? toast;

  /// The style of [TermBanner], under each one's own `style:`. Reads fill (the background), edge (the bar).
  final TermStyle? banner;

  /// The style of [TermProgressBar], under each one's own `style:`. Reads fill (the blocks), edge (the dots left).
  final TermStyle? progress;

  /// The style of [TermSpinner], and [TermPullToRefresh]'s line, under each one's own `style:`. Reads foreground (the dots).
  final TermStyle? spinner;

  /// The style of [TermMeter], under each one's own `style:`. Reads fill (the blocks, over the tone), edge (the dots left).
  final TermStyle? meter;

  /// The style of [TermSkeleton], under each one's own `style:`. Reads fill (the shade).
  final TermStyle? skeleton;

  /// The style of [TermSparkline], [TermBarChart], [TermLineChart] and [TermAreaChart], under each one's own `style:`. Reads foreground (the marks), edge (the axes).
  final TermStyle? chart;

  /// A copy with the given slots replaced.
  TermComponentThemes copyWith({
    TermStyle? button,
    TermStyle? filledButton,
    TermStyle? destructiveButton,
    TermStyle? iconButton,
    TermStyle? link,
    TermStyle? toggleGroup,
    TermStyle? splitButton,
    TermStyle? chip,
    TermStyle? tag,
    TermStyle? badge,
    TermStyle? key,
    TermStyle? textField,
    TermStyle? select,
    TermStyle? checkbox,
    TermStyle? radio,
    TermStyle? switchTheme,
    TermStyle? slider,
    TermStyle? rating,
    TermStyle? otpField,
    TermStyle? calendar,
    TermStyle? colorPicker,
    TermStyle? topBar,
    TermStyle? tabBar,
    TermStyle? navigationBar,
    TermStyle? sideBar,
    TermStyle? statusLine,
    TermStyle? breadcrumb,
    TermStyle? pagination,
    TermStyle? steps,
    TermStyle? menuBar,
    TermStyle? pane,
    TermStyle? listTile,
    TermStyle? sectionHeader,
    TermStyle? disclosure,
    TermStyle? table,
    TermStyle? tree,
    TermStyle? timeline,
    TermStyle? avatar,
    TermStyle? divider,
    TermStyle? scrollbar,
    TermStyle? splitView,
    TermStyle? descriptionList,
    TermStyle? emptyState,
    TermStyle? media,
    TermStyle? menu,
    TermStyle? dialog,
    TermStyle? sheet,
    TermStyle? popover,
    TermStyle? tooltip,
    TermStyle? buttonGroup,
    TermStyle? caret,
    TermStyle? contextMenu,
    TermStyle? toast,
    TermStyle? banner,
    TermStyle? progress,
    TermStyle? spinner,
    TermStyle? meter,
    TermStyle? skeleton,
    TermStyle? chart,
  }) => TermComponentThemes(
    button: button ?? this.button,
    filledButton: filledButton ?? this.filledButton,
    destructiveButton: destructiveButton ?? this.destructiveButton,
    iconButton: iconButton ?? this.iconButton,
    link: link ?? this.link,
    toggleGroup: toggleGroup ?? this.toggleGroup,
    splitButton: splitButton ?? this.splitButton,
    chip: chip ?? this.chip,
    tag: tag ?? this.tag,
    badge: badge ?? this.badge,
    key: key ?? this.key,
    textField: textField ?? this.textField,
    select: select ?? this.select,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    slider: slider ?? this.slider,
    rating: rating ?? this.rating,
    otpField: otpField ?? this.otpField,
    calendar: calendar ?? this.calendar,
    colorPicker: colorPicker ?? this.colorPicker,
    topBar: topBar ?? this.topBar,
    tabBar: tabBar ?? this.tabBar,
    navigationBar: navigationBar ?? this.navigationBar,
    sideBar: sideBar ?? this.sideBar,
    statusLine: statusLine ?? this.statusLine,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    pagination: pagination ?? this.pagination,
    steps: steps ?? this.steps,
    menuBar: menuBar ?? this.menuBar,
    pane: pane ?? this.pane,
    listTile: listTile ?? this.listTile,
    sectionHeader: sectionHeader ?? this.sectionHeader,
    disclosure: disclosure ?? this.disclosure,
    table: table ?? this.table,
    tree: tree ?? this.tree,
    timeline: timeline ?? this.timeline,
    avatar: avatar ?? this.avatar,
    divider: divider ?? this.divider,
    scrollbar: scrollbar ?? this.scrollbar,
    splitView: splitView ?? this.splitView,
    descriptionList: descriptionList ?? this.descriptionList,
    emptyState: emptyState ?? this.emptyState,
    media: media ?? this.media,
    menu: menu ?? this.menu,
    dialog: dialog ?? this.dialog,
    sheet: sheet ?? this.sheet,
    popover: popover ?? this.popover,
    tooltip: tooltip ?? this.tooltip,
    buttonGroup: buttonGroup ?? this.buttonGroup,
    caret: caret ?? this.caret,
    contextMenu: contextMenu ?? this.contextMenu,
    toast: toast ?? this.toast,
    banner: banner ?? this.banner,
    progress: progress ?? this.progress,
    spinner: spinner ?? this.spinner,
    meter: meter ?? this.meter,
    skeleton: skeleton ?? this.skeleton,
    chart: chart ?? this.chart,
  );

  /// Each slot from [a] to [b] at [t], state by state.
  static TermComponentThemes lerp(
    TermComponentThemes a,
    TermComponentThemes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    TermStyle? s(TermStyle? x, TermStyle? y) => RawStyle.lerp(x, y, t);
    return TermComponentThemes(
      button: s(a.button, b.button),
      filledButton: s(a.filledButton, b.filledButton),
      destructiveButton: s(a.destructiveButton, b.destructiveButton),
      iconButton: s(a.iconButton, b.iconButton),
      link: s(a.link, b.link),
      toggleGroup: s(a.toggleGroup, b.toggleGroup),
      splitButton: s(a.splitButton, b.splitButton),
      chip: s(a.chip, b.chip),
      tag: s(a.tag, b.tag),
      badge: s(a.badge, b.badge),
      key: s(a.key, b.key),
      textField: s(a.textField, b.textField),
      select: s(a.select, b.select),
      checkbox: s(a.checkbox, b.checkbox),
      radio: s(a.radio, b.radio),
      switchTheme: s(a.switchTheme, b.switchTheme),
      slider: s(a.slider, b.slider),
      rating: s(a.rating, b.rating),
      otpField: s(a.otpField, b.otpField),
      calendar: s(a.calendar, b.calendar),
      colorPicker: s(a.colorPicker, b.colorPicker),
      topBar: s(a.topBar, b.topBar),
      tabBar: s(a.tabBar, b.tabBar),
      navigationBar: s(a.navigationBar, b.navigationBar),
      sideBar: s(a.sideBar, b.sideBar),
      statusLine: s(a.statusLine, b.statusLine),
      breadcrumb: s(a.breadcrumb, b.breadcrumb),
      pagination: s(a.pagination, b.pagination),
      steps: s(a.steps, b.steps),
      menuBar: s(a.menuBar, b.menuBar),
      pane: s(a.pane, b.pane),
      listTile: s(a.listTile, b.listTile),
      sectionHeader: s(a.sectionHeader, b.sectionHeader),
      disclosure: s(a.disclosure, b.disclosure),
      table: s(a.table, b.table),
      tree: s(a.tree, b.tree),
      timeline: s(a.timeline, b.timeline),
      avatar: s(a.avatar, b.avatar),
      divider: s(a.divider, b.divider),
      scrollbar: s(a.scrollbar, b.scrollbar),
      splitView: s(a.splitView, b.splitView),
      descriptionList: s(a.descriptionList, b.descriptionList),
      emptyState: s(a.emptyState, b.emptyState),
      media: s(a.media, b.media),
      menu: s(a.menu, b.menu),
      dialog: s(a.dialog, b.dialog),
      sheet: s(a.sheet, b.sheet),
      popover: s(a.popover, b.popover),
      tooltip: s(a.tooltip, b.tooltip),
      buttonGroup: s(a.buttonGroup, b.buttonGroup),
      caret: s(a.caret, b.caret),
      contextMenu: s(a.contextMenu, b.contextMenu),
      toast: s(a.toast, b.toast),
      banner: s(a.banner, b.banner),
      progress: s(a.progress, b.progress),
      spinner: s(a.spinner, b.spinner),
      meter: s(a.meter, b.meter),
      skeleton: s(a.skeleton, b.skeleton),
      chart: s(a.chart, b.chart),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TermComponentThemes &&
      other.button == button &&
      other.filledButton == filledButton &&
      other.destructiveButton == destructiveButton &&
      other.iconButton == iconButton &&
      other.link == link &&
      other.toggleGroup == toggleGroup &&
      other.splitButton == splitButton &&
      other.chip == chip &&
      other.tag == tag &&
      other.badge == badge &&
      other.key == key &&
      other.textField == textField &&
      other.select == select &&
      other.checkbox == checkbox &&
      other.radio == radio &&
      other.switchTheme == switchTheme &&
      other.slider == slider &&
      other.rating == rating &&
      other.otpField == otpField &&
      other.calendar == calendar &&
      other.colorPicker == colorPicker &&
      other.topBar == topBar &&
      other.tabBar == tabBar &&
      other.navigationBar == navigationBar &&
      other.sideBar == sideBar &&
      other.statusLine == statusLine &&
      other.breadcrumb == breadcrumb &&
      other.pagination == pagination &&
      other.steps == steps &&
      other.menuBar == menuBar &&
      other.pane == pane &&
      other.listTile == listTile &&
      other.sectionHeader == sectionHeader &&
      other.disclosure == disclosure &&
      other.table == table &&
      other.tree == tree &&
      other.timeline == timeline &&
      other.avatar == avatar &&
      other.divider == divider &&
      other.scrollbar == scrollbar &&
      other.splitView == splitView &&
      other.descriptionList == descriptionList &&
      other.emptyState == emptyState &&
      other.media == media &&
      other.menu == menu &&
      other.dialog == dialog &&
      other.sheet == sheet &&
      other.popover == popover &&
      other.tooltip == tooltip &&
      other.buttonGroup == buttonGroup &&
      other.caret == caret &&
      other.contextMenu == contextMenu &&
      other.toast == toast &&
      other.banner == banner &&
      other.progress == progress &&
      other.spinner == spinner &&
      other.meter == meter &&
      other.skeleton == skeleton &&
      other.chart == chart;

  @override
  int get hashCode => Object.hashAll([
    button,
    filledButton,
    destructiveButton,
    iconButton,
    link,
    toggleGroup,
    splitButton,
    chip,
    tag,
    badge,
    key,
    textField,
    select,
    checkbox,
    radio,
    switchTheme,
    slider,
    rating,
    otpField,
    calendar,
    colorPicker,
    topBar,
    tabBar,
    navigationBar,
    sideBar,
    statusLine,
    breadcrumb,
    pagination,
    steps,
    menuBar,
    pane,
    listTile,
    sectionHeader,
    disclosure,
    table,
    tree,
    timeline,
    avatar,
    divider,
    scrollbar,
    splitView,
    descriptionList,
    emptyState,
    media,
    menu,
    dialog,
    sheet,
    popover,
    tooltip,
    buttonGroup,
    caret,
    contextMenu,
    toast,
    banner,
    progress,
    spinner,
    meter,
    skeleton,
    chart,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, value) in <(String, TermStyle?)>[
      ('button', button),
      ('filledButton', filledButton),
      ('destructiveButton', destructiveButton),
      ('iconButton', iconButton),
      ('link', link),
      ('toggleGroup', toggleGroup),
      ('splitButton', splitButton),
      ('chip', chip),
      ('tag', tag),
      ('badge', badge),
      ('key', key),
      ('textField', textField),
      ('select', select),
      ('checkbox', checkbox),
      ('radio', radio),
      ('switchTheme', switchTheme),
      ('slider', slider),
      ('rating', rating),
      ('otpField', otpField),
      ('calendar', calendar),
      ('colorPicker', colorPicker),
      ('topBar', topBar),
      ('tabBar', tabBar),
      ('navigationBar', navigationBar),
      ('sideBar', sideBar),
      ('statusLine', statusLine),
      ('breadcrumb', breadcrumb),
      ('pagination', pagination),
      ('steps', steps),
      ('menuBar', menuBar),
      ('pane', pane),
      ('listTile', listTile),
      ('sectionHeader', sectionHeader),
      ('disclosure', disclosure),
      ('table', table),
      ('tree', tree),
      ('timeline', timeline),
      ('avatar', avatar),
      ('divider', divider),
      ('scrollbar', scrollbar),
      ('splitView', splitView),
      ('descriptionList', descriptionList),
      ('emptyState', emptyState),
      ('media', media),
      ('menu', menu),
      ('dialog', dialog),
      ('sheet', sheet),
      ('popover', popover),
      ('tooltip', tooltip),
      ('buttonGroup', buttonGroup),
      ('caret', caret),
      ('contextMenu', contextMenu),
      ('toast', toast),
      ('banner', banner),
      ('progress', progress),
      ('spinner', spinner),
      ('meter', meter),
      ('skeleton', skeleton),
      ('chart', chart),
    ]) {
      properties.add(
        DiagnosticsProperty<TermStyle>(name, value, defaultValue: null),
      );
    }
  }
}
