/// How one part looks, set on the widget (`style:`) or theme-wide (the
/// component themes on `LedgerThemeData.components`), as Material's
/// `ButtonStyle` and its themes are.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf;

/// How one part looks: ui_core's [RawStyle], under Ledger's name. Every
/// slot resolves for the part's states ([WidgetState.disabled],
/// [WidgetState.hovered], [WidgetState.focused], [WidgetState.pressed],
/// [WidgetState.selected]).
///
/// A part reads each slot from its own `style:` first, then from its
/// component theme on `LedgerThemeData.components`, then from the theme's
/// own roles (its colours, papers, rules and corners). A slot that is null, or
/// resolves to null for the states at hand, falls through to the next.
///
/// | slot | what it sets in Ledger |
/// |---|---|
/// | `fill` | the paper of the surface |
/// | `foreground` | the text colour of its text and glyphs |
/// | `edge` | the rule round it, at the surface's own width |
/// | `overlay` | an overlay over the surface in the states it names |
/// | `side` | the whole rule, text colour and width; it wins over `edge` |
/// | `corners` | a step of the theme's corner scale at each corner, start and end as the text reads |
/// | `shape` | the outline as drawn (a rounded rectangle, a stadium, a circle); it wins over `corners` |
/// | `padding` | the space between the rule and what stands inside |
/// | `minimumSize` | the least the surface stands; its tap target stays the minimum tap target round it |
/// | `textStyle` | the text's style, merged over Ledger's (its text colour comes from `foreground`) |
/// | `iconSize` | a glyph's size |
///
/// Each part's doc says which slots it reads.
///
/// ```dart
/// LedgerButton(
///   Text('Export'),
///   onPressed: export,
///   style: LedgerStyle(
///     shape: const WidgetStatePropertyAll(StadiumBorder()),
///     padding: const WidgetStatePropertyAll(
///       EdgeInsets.symmetric(horizontal: 24),
///     ),
///   ),
/// )
/// ```
typedef LedgerStyle = RawStyle;

/// A part's style layers read at its states: its own `style:`, then its
/// component theme (first wins). ui_core's [RawStyleOf] under Ledger's
/// name.
///
/// ```dart
/// final look = LedgerStyleOf([style, t.components.chip], states);
/// final paper = look.backgroundColor ?? t.surface;
/// ```
typedef LedgerStyleOf = RawStyleOf;

/// Every component theme in one, as `ThemeData` holds Material's: what
/// `LedgerThemeData.components` carries and lerps. Each is null until an
/// app sets it, and a null one leaves its parts as the book draws them.
///
/// ```dart
/// final theme = LedgerThemeData.light().copyWith(
///   components: const LedgerComponentThemes(
///     chip: LedgerStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
///   ),
/// );
/// ```
@immutable
class LedgerComponentThemes with Diagnosticable {
  /// The named themes; every other null.
  const LedgerComponentThemes({
    this.button,
    this.filledButton,
    this.inkButton,
    this.textButton,
    this.iconButton,
    this.textField,
    this.chip,
    this.checkbox,
    this.switchTheme,
    this.segmentedControl,
    this.toggleGroup,
    this.badge,
    this.banner,
    this.tooltip,
    this.toast,
    this.dialog,
    this.slip,
    this.radio,
    this.select,
    this.menu,
    this.tabs,
    this.sheet,
    this.sideSheet,
    this.popover,
    this.tag,
    this.pill,
    this.seal,
    this.receipt,
    this.stub,
    this.figure,
    this.leader,
    this.avatar,
    this.slider,
    this.progress,
    this.dataTable,
    this.calendar,
    this.topBar,
    this.navBar,
    this.disclosure,
    this.timeline,
    this.chart,
    this.emptyState,
    this.card,
    this.head,
    this.row,
    this.quickActions,
    this.notice,
    this.pagination,
    this.kbd,
    this.stepper,
    this.divider,
    this.media,
    this.swipeActions,
    this.scrollbar,
    this.actionBar,
    this.carousel,
    this.fileUpload,
  });

  /// `LedgerButton`, the ringed action.
  final LedgerStyle? button;

  /// `LedgerButton.filled`, the page's one action.
  final LedgerStyle? filledButton;

  /// `LedgerButton.ink`, the firm action on a raised surface.
  final LedgerStyle? inkButton;

  /// `LedgerButton.text`, text alone.
  final LedgerStyle? textButton;

  /// `LedgerIconButton` and `LedgerBell`.
  final LedgerStyle? iconButton;

  /// Every ruled field line: `LedgerTextField`, `LedgerPasswordField`, `LedgerTextArea`, `LedgerSearchField` and `LedgerCodeField`.
  final LedgerStyle? textField;

  /// `LedgerChip`.
  final LedgerStyle? chip;

  /// `LedgerCheckbox`'s box.
  final LedgerStyle? checkbox;

  /// `LedgerSwitch`'s track.
  final LedgerStyle? switchTheme;

  /// `LedgerSegmentedControl`'s chosen segment's surface.
  final LedgerStyle? segmentedControl;

  /// Each pill of `LedgerToggleGroup` and `LedgerFilters`.
  final LedgerStyle? toggleGroup;

  /// `LedgerBadge`.
  final LedgerStyle? badge;

  /// `LedgerBanner`.
  final LedgerStyle? banner;

  /// `LedgerTooltip`'s slip.
  final LedgerStyle? tooltip;

  /// `LedgerToastCard`, every toast `LedgerToast.show` raises.
  final LedgerStyle? toast;

  /// `LedgerDialog`'s card.
  final LedgerStyle? dialog;

  /// `LedgerSlip`, the paper slip a page's groups sit on, and the slips built on it.
  final LedgerStyle? slip;

  /// `LedgerRadio`'s ring.
  final LedgerStyle? radio;

  /// The line of `LedgerSelect`, `LedgerCombobox` and `LedgerMultiSelect`, over `textField`.
  final LedgerStyle? select;

  /// The lists a select, a combobox, a menu and the command palette open, and their options.
  final LedgerStyle? menu;

  /// `LedgerTabs`.
  final LedgerStyle? tabs;

  /// A bottom sheet's card and head, and `LedgerActionSheet`.
  final LedgerStyle? sheet;

  /// `LedgerSideSheet`.
  final LedgerStyle? sideSheet;

  /// `LedgerPopover`'s card.
  final LedgerStyle? popover;

  /// `LedgerTag`.
  final LedgerStyle? tag;

  /// `LedgerPill` and `LedgerDateTab`.
  final LedgerStyle? pill;

  /// `LedgerSeal`, the record's stamp.
  final LedgerStyle? seal;

  /// `LedgerReceipt`, `LedgerCheque` and their heads and bands.
  final LedgerStyle? receipt;

  /// `LedgerStub`.
  final LedgerStyle? stub;

  /// `LedgerFigure`, `LedgerAmount` and the total a statement closes on.
  final LedgerStyle? figure;

  /// `LedgerLeaderLine` and `LedgerLeaderFill`.
  final LedgerStyle? leader;

  /// `LedgerAvatar`, `LedgerMonogram` and each surface of `LedgerAvatarStack`.
  final LedgerStyle? avatar;

  /// `LedgerSlider` and `LedgerRangeSlider`.
  final LedgerStyle? slider;

  /// `LedgerProgressBar`, `LedgerProgressRing`, `LedgerStepProgress` and `LedgerSkeleton`.
  final LedgerStyle? progress;

  /// `LedgerDataTable`.
  final LedgerStyle? dataTable;

  /// `LedgerDatePicker`, `LedgerDateRangePicker` and `LedgerWeekStrip`.
  final LedgerStyle? calendar;

  /// `LedgerTopBar`, `LedgerMasthead`, `LedgerBack` and `LedgerBreadcrumb`.
  final LedgerStyle? topBar;

  /// `LedgerNavBar`, `LedgerSideBar` and their destinations.
  final LedgerStyle? navBar;

  /// `LedgerDisclosure`.
  final LedgerStyle? disclosure;

  /// `LedgerTimeline`.
  final LedgerStyle? timeline;

  /// Every chart: its plot, its marks and its key.
  final LedgerStyle? chart;

  /// `LedgerEmptyState`, `LedgerErrorState` and `LedgerLoadingState`.
  final LedgerStyle? emptyState;

  /// `LedgerCardFace`, `LedgerCardDetails` and the cards a page sets on its paper.
  final LedgerStyle? card;

  /// A section's head: `LedgerHead`, its `LedgerMoreLink`, `LedgerRecordHead` and `LedgerMonthRule`.
  final LedgerStyle? head;

  /// A record's rows: `LedgerRow`, `LedgerKeyValue`, the register's and the settings' rows.
  final LedgerStyle? row;

  /// `LedgerQuickActions`: each way's ring, text and rules.
  final LedgerStyle? quickActions;

  /// The notes and flags a page sets in its run: `LedgerNoteRow`, `LedgerFlag`, `LedgerFrozenBanner`.
  final LedgerStyle? notice;

  /// `LedgerPagination` and `LedgerPageDots`.
  final LedgerStyle? pagination;

  /// `LedgerKbd`.
  final LedgerStyle? kbd;

  /// `LedgerStepper`: its rings and its sum.
  final LedgerStyle? stepper;

  /// `LedgerDivider`: its rule and its text.
  final LedgerStyle? divider;

  /// `LedgerMedia`: its frame, its corners and its caption.
  final LedgerStyle? media;

  /// `LedgerSwipeActions`: each action's paper, text colour, text, glyph and width.
  final LedgerStyle? swipeActions;

  /// `LedgerScrollArea`: its thumb's colour, thickness and corners, and the area's focus ring.
  final LedgerStyle? scrollbar;

  /// `LedgerActionBar`: its band's or card's paper, rule, corners, lift, space and height, and its summary's text.
  final LedgerStyle? actionBar;

  /// `LedgerCarousel`: its slides' corners and space, its height, its focus ring and its arrows' glyphs.
  final LedgerStyle? carousel;

  /// `LedgerFileUpload`: its drop zone's dashed rule, text colour, paper, corners, space, height, text and glyph.
  final LedgerStyle? fileUpload;

  List<LedgerStyle?> get _all => [
    button,
    filledButton,
    inkButton,
    textButton,
    iconButton,
    textField,
    chip,
    checkbox,
    switchTheme,
    segmentedControl,
    toggleGroup,
    badge,
    banner,
    tooltip,
    toast,
    dialog,
    slip,
    radio,
    select,
    menu,
    tabs,
    sheet,
    sideSheet,
    popover,
    tag,
    pill,
    seal,
    receipt,
    stub,
    figure,
    leader,
    avatar,
    slider,
    progress,
    dataTable,
    calendar,
    topBar,
    navBar,
    disclosure,
    timeline,
    chart,
    emptyState,
    card,
    head,
    row,
    quickActions,
    notice,
    pagination,
    kbd,
    stepper,
    divider,
    media,
    swipeActions,
    scrollbar,
    actionBar,
    carousel,
    fileUpload,
  ];

  static const List<String> _names = [
    'button',
    'filledButton',
    'inkButton',
    'textButton',
    'iconButton',
    'textField',
    'chip',
    'checkbox',
    'switchTheme',
    'segmentedControl',
    'toggleGroup',
    'badge',
    'banner',
    'tooltip',
    'toast',
    'dialog',
    'slip',
    'radio',
    'select',
    'menu',
    'tabs',
    'sheet',
    'sideSheet',
    'popover',
    'tag',
    'pill',
    'seal',
    'receipt',
    'stub',
    'figure',
    'leader',
    'avatar',
    'slider',
    'progress',
    'dataTable',
    'calendar',
    'topBar',
    'navBar',
    'disclosure',
    'timeline',
    'chart',
    'emptyState',
    'card',
    'head',
    'row',
    'quickActions',
    'notice',
    'pagination',
    'kbd',
    'stepper',
    'divider',
    'media',
    'swipeActions',
    'scrollbar',
    'actionBar',
    'carousel',
    'fileUpload',
  ];

  /// True when no component theme is set.
  bool get isEmpty => _all.every((s) => s == null);

  /// This with the named themes changed.
  LedgerComponentThemes copyWith({
    LedgerStyle? button,
    LedgerStyle? filledButton,
    LedgerStyle? inkButton,
    LedgerStyle? textButton,
    LedgerStyle? iconButton,
    LedgerStyle? textField,
    LedgerStyle? chip,
    LedgerStyle? checkbox,
    LedgerStyle? switchTheme,
    LedgerStyle? segmentedControl,
    LedgerStyle? toggleGroup,
    LedgerStyle? badge,
    LedgerStyle? banner,
    LedgerStyle? tooltip,
    LedgerStyle? toast,
    LedgerStyle? dialog,
    LedgerStyle? slip,
    LedgerStyle? radio,
    LedgerStyle? select,
    LedgerStyle? menu,
    LedgerStyle? tabs,
    LedgerStyle? sheet,
    LedgerStyle? sideSheet,
    LedgerStyle? popover,
    LedgerStyle? tag,
    LedgerStyle? pill,
    LedgerStyle? seal,
    LedgerStyle? receipt,
    LedgerStyle? stub,
    LedgerStyle? figure,
    LedgerStyle? leader,
    LedgerStyle? avatar,
    LedgerStyle? slider,
    LedgerStyle? progress,
    LedgerStyle? dataTable,
    LedgerStyle? calendar,
    LedgerStyle? topBar,
    LedgerStyle? navBar,
    LedgerStyle? disclosure,
    LedgerStyle? timeline,
    LedgerStyle? chart,
    LedgerStyle? emptyState,
    LedgerStyle? card,
    LedgerStyle? head,
    LedgerStyle? row,
    LedgerStyle? quickActions,
    LedgerStyle? notice,
    LedgerStyle? pagination,
    LedgerStyle? kbd,
    LedgerStyle? stepper,
    LedgerStyle? divider,
    LedgerStyle? media,
    LedgerStyle? swipeActions,
    LedgerStyle? scrollbar,
    LedgerStyle? actionBar,
    LedgerStyle? carousel,
    LedgerStyle? fileUpload,
  }) => LedgerComponentThemes(
    button: button ?? this.button,
    filledButton: filledButton ?? this.filledButton,
    inkButton: inkButton ?? this.inkButton,
    textButton: textButton ?? this.textButton,
    iconButton: iconButton ?? this.iconButton,
    textField: textField ?? this.textField,
    chip: chip ?? this.chip,
    checkbox: checkbox ?? this.checkbox,
    switchTheme: switchTheme ?? this.switchTheme,
    segmentedControl: segmentedControl ?? this.segmentedControl,
    toggleGroup: toggleGroup ?? this.toggleGroup,
    badge: badge ?? this.badge,
    banner: banner ?? this.banner,
    tooltip: tooltip ?? this.tooltip,
    toast: toast ?? this.toast,
    dialog: dialog ?? this.dialog,
    slip: slip ?? this.slip,
    radio: radio ?? this.radio,
    select: select ?? this.select,
    menu: menu ?? this.menu,
    tabs: tabs ?? this.tabs,
    sheet: sheet ?? this.sheet,
    sideSheet: sideSheet ?? this.sideSheet,
    popover: popover ?? this.popover,
    tag: tag ?? this.tag,
    pill: pill ?? this.pill,
    seal: seal ?? this.seal,
    receipt: receipt ?? this.receipt,
    stub: stub ?? this.stub,
    figure: figure ?? this.figure,
    leader: leader ?? this.leader,
    avatar: avatar ?? this.avatar,
    slider: slider ?? this.slider,
    progress: progress ?? this.progress,
    dataTable: dataTable ?? this.dataTable,
    calendar: calendar ?? this.calendar,
    topBar: topBar ?? this.topBar,
    navBar: navBar ?? this.navBar,
    disclosure: disclosure ?? this.disclosure,
    timeline: timeline ?? this.timeline,
    chart: chart ?? this.chart,
    emptyState: emptyState ?? this.emptyState,
    card: card ?? this.card,
    head: head ?? this.head,
    row: row ?? this.row,
    quickActions: quickActions ?? this.quickActions,
    notice: notice ?? this.notice,
    pagination: pagination ?? this.pagination,
    kbd: kbd ?? this.kbd,
    stepper: stepper ?? this.stepper,
    divider: divider ?? this.divider,
    media: media ?? this.media,
    swipeActions: swipeActions ?? this.swipeActions,
    scrollbar: scrollbar ?? this.scrollbar,
    actionBar: actionBar ?? this.actionBar,
    carousel: carousel ?? this.carousel,
    fileUpload: fileUpload ?? this.fileUpload,
  );

  /// This with [other]'s themes over it, slot by slot: a slot [other] sets
  /// wins, one it leaves null keeps this one's.
  LedgerComponentThemes merge(LedgerComponentThemes? other) {
    if (other == null || other.isEmpty) return this;
    LedgerStyle? m(LedgerStyle? mine, LedgerStyle? theirs) =>
        theirs == null ? mine : theirs.merge(mine);
    return LedgerComponentThemes(
      button: m(button, other.button),
      filledButton: m(filledButton, other.filledButton),
      inkButton: m(inkButton, other.inkButton),
      textButton: m(textButton, other.textButton),
      iconButton: m(iconButton, other.iconButton),
      textField: m(textField, other.textField),
      chip: m(chip, other.chip),
      checkbox: m(checkbox, other.checkbox),
      switchTheme: m(switchTheme, other.switchTheme),
      segmentedControl: m(segmentedControl, other.segmentedControl),
      toggleGroup: m(toggleGroup, other.toggleGroup),
      badge: m(badge, other.badge),
      banner: m(banner, other.banner),
      tooltip: m(tooltip, other.tooltip),
      toast: m(toast, other.toast),
      dialog: m(dialog, other.dialog),
      slip: m(slip, other.slip),
      radio: m(radio, other.radio),
      select: m(select, other.select),
      menu: m(menu, other.menu),
      tabs: m(tabs, other.tabs),
      sheet: m(sheet, other.sheet),
      sideSheet: m(sideSheet, other.sideSheet),
      popover: m(popover, other.popover),
      tag: m(tag, other.tag),
      pill: m(pill, other.pill),
      seal: m(seal, other.seal),
      receipt: m(receipt, other.receipt),
      stub: m(stub, other.stub),
      figure: m(figure, other.figure),
      leader: m(leader, other.leader),
      avatar: m(avatar, other.avatar),
      slider: m(slider, other.slider),
      progress: m(progress, other.progress),
      dataTable: m(dataTable, other.dataTable),
      calendar: m(calendar, other.calendar),
      topBar: m(topBar, other.topBar),
      navBar: m(navBar, other.navBar),
      disclosure: m(disclosure, other.disclosure),
      timeline: m(timeline, other.timeline),
      chart: m(chart, other.chart),
      emptyState: m(emptyState, other.emptyState),
      card: m(card, other.card),
      head: m(head, other.head),
      row: m(row, other.row),
      quickActions: m(quickActions, other.quickActions),
      notice: m(notice, other.notice),
      pagination: m(pagination, other.pagination),
      kbd: m(kbd, other.kbd),
      stepper: m(stepper, other.stepper),
      divider: m(divider, other.divider),
      media: m(media, other.media),
      swipeActions: m(swipeActions, other.swipeActions),
      scrollbar: m(scrollbar, other.scrollbar),
      actionBar: m(actionBar, other.actionBar),
      carousel: m(carousel, other.carousel),
      fileUpload: m(fileUpload, other.fileUpload),
    );
  }

  /// Between [a] and [b], theme by theme.
  static LedgerComponentThemes lerp(
    LedgerComponentThemes a,
    LedgerComponentThemes b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    LedgerStyle? l(LedgerStyle? x, LedgerStyle? y) => RawStyle.lerp(x, y, t);
    return LedgerComponentThemes(
      button: l(a.button, b.button),
      filledButton: l(a.filledButton, b.filledButton),
      inkButton: l(a.inkButton, b.inkButton),
      textButton: l(a.textButton, b.textButton),
      iconButton: l(a.iconButton, b.iconButton),
      textField: l(a.textField, b.textField),
      chip: l(a.chip, b.chip),
      checkbox: l(a.checkbox, b.checkbox),
      switchTheme: l(a.switchTheme, b.switchTheme),
      segmentedControl: l(a.segmentedControl, b.segmentedControl),
      toggleGroup: l(a.toggleGroup, b.toggleGroup),
      badge: l(a.badge, b.badge),
      banner: l(a.banner, b.banner),
      tooltip: l(a.tooltip, b.tooltip),
      toast: l(a.toast, b.toast),
      dialog: l(a.dialog, b.dialog),
      slip: l(a.slip, b.slip),
      radio: l(a.radio, b.radio),
      select: l(a.select, b.select),
      menu: l(a.menu, b.menu),
      tabs: l(a.tabs, b.tabs),
      sheet: l(a.sheet, b.sheet),
      sideSheet: l(a.sideSheet, b.sideSheet),
      popover: l(a.popover, b.popover),
      tag: l(a.tag, b.tag),
      pill: l(a.pill, b.pill),
      seal: l(a.seal, b.seal),
      receipt: l(a.receipt, b.receipt),
      stub: l(a.stub, b.stub),
      figure: l(a.figure, b.figure),
      leader: l(a.leader, b.leader),
      avatar: l(a.avatar, b.avatar),
      slider: l(a.slider, b.slider),
      progress: l(a.progress, b.progress),
      dataTable: l(a.dataTable, b.dataTable),
      calendar: l(a.calendar, b.calendar),
      topBar: l(a.topBar, b.topBar),
      navBar: l(a.navBar, b.navBar),
      disclosure: l(a.disclosure, b.disclosure),
      timeline: l(a.timeline, b.timeline),
      chart: l(a.chart, b.chart),
      emptyState: l(a.emptyState, b.emptyState),
      card: l(a.card, b.card),
      head: l(a.head, b.head),
      row: l(a.row, b.row),
      quickActions: l(a.quickActions, b.quickActions),
      notice: l(a.notice, b.notice),
      pagination: l(a.pagination, b.pagination),
      kbd: l(a.kbd, b.kbd),
      stepper: l(a.stepper, b.stepper),
      divider: l(a.divider, b.divider),
      media: l(a.media, b.media),
      swipeActions: l(a.swipeActions, b.swipeActions),
      scrollbar: l(a.scrollbar, b.scrollbar),
      actionBar: l(a.actionBar, b.actionBar),
      carousel: l(a.carousel, b.carousel),
      fileUpload: l(a.fileUpload, b.fileUpload),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < all.length; i++) {
      properties.add(
        DiagnosticsProperty<LedgerStyle>(_names[i], all[i], defaultValue: null),
      );
    }
  }
}
