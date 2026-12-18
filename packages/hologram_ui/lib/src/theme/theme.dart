import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'effects.dart';
import 'merge.dart';
import 'text_theme.dart';

/// Hologram's motion tokens.
///
/// Light changes quickly and calmly: a state eases out in about 150 ms, a
/// surface materialises from its emitter in 210 ms and goes in 160 ms. Under
/// Reduce Motion ui_core cuts each to a short crossfade, and a surface's
/// pulse and jitter do not play.
///
/// {@category Theme}
@immutable
class HologramMotion with Diagnosticable {
  /// Hologram's tokens, each replaceable.
  const HologramMotion({
    this.state = const RawMotion.timed(
      duration: Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
    ),
    this.toggle = const RawMotion.timed(
      duration: Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    ),
    this.materialize = const RawMotion.timed(
      duration: Duration(milliseconds: 210),
      curve: Curves.easeOutCubic,
      reverseDuration: Duration(milliseconds: 160),
      reverseCurve: Curves.easeInQuad,
    ),
    this.travel = const RawMotion.timed(
      duration: Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    ),
  });

  /// Hologram's own motion.
  static const HologramMotion standard = HologramMotion();

  /// No motion: every part lands at once.
  static const HologramMotion off = HologramMotion(
    state: RawMotion.none,
    toggle: RawMotion.none,
    materialize: RawMotion.none,
    travel: RawMotion.none,
  );

  /// Hover, press, focus and selection moving a surface's light (150 ms).
  final RawMotion state;

  /// A switch's knob, a check drawn, a value moving along its track (180 ms).
  final RawMotion toggle;

  /// A dialog, menu, sheet or toast building from its emitter line (210 ms
  /// in, 160 ms out).
  final RawMotion materialize;

  /// A page, a tab's indicator, the theme moving (240 ms).
  final RawMotion travel;

  /// A copy with the tokens given changed.
  HologramMotion copyWith({
    RawMotion? state,
    RawMotion? toggle,
    RawMotion? materialize,
    RawMotion? travel,
  }) => HologramMotion(
    state: state ?? this.state,
    toggle: toggle ?? this.toggle,
    materialize: materialize ?? this.materialize,
    travel: travel ?? this.travel,
  );

  @override
  bool operator ==(Object other) =>
      other is HologramMotion &&
      other.state == state &&
      other.toggle == toggle &&
      other.materialize == materialize &&
      other.travel == travel;

  @override
  int get hashCode => Object.hash(state, toggle, materialize, travel);
}

/// Hologram's own glyph roles, beyond ui_core's.
///
/// {@category Theme}
abstract final class HologramGlyph {
  /// Nothing here yet: an empty list, an empty search.
  static const RawGlyph empty = RawGlyph('hologram.empty');

  /// A picture that has not loaded.
  static const RawGlyph image = RawGlyph('hologram.image');
}

/// Hologram's theme: its colours, effects, type, motion and part styles.
///
/// [HologramThemeData.night] is the projection in a dark room, the look's
/// home; [HologramThemeData.day] the same light drawn on a lit table. Each
/// takes a hue and a chroma for an app's own light, or whole [HologramColors].
///
/// ```dart
/// HologramApp(
///   theme: HologramThemeData.day(),
///   darkTheme: HologramThemeData.night(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class HologramThemeData with Diagnosticable {
  /// A theme of every value given.
  const HologramThemeData({
    required this.colors,
    required this.textTheme,
    this.effects = HologramEffects.calm,
    this.motion = HologramMotion.standard,
    this.controlHeight = 40,
    this.controlRadius = 10,
    this.panelRadius = 14,
    this.tapTargets = defaultTapTargets,
    this.glyphs = lucide,
    this.extensions = RawThemeExtensions.empty,
    this.merges = const HologramMerges(),
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.sliderStyle,
    this.selectStyle,
    this.menuStyle,
    this.tabsStyle,
    this.chipStyle,
    this.cardStyle,
    this.listRowStyle,
    this.dialogStyle,
    this.toastStyle,
    this.progressStyle,
    this.appBarStyle,
    this.scaffoldStyle,
    this.navigationStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.linkStyle,
    this.kbdStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.segmentedStyle,
    this.splitButtonStyle,
    this.toolbarStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.sheetStyle,
    this.actionSheetStyle,
    this.tourStyle,
    this.otpFieldStyle,
    this.numberFieldStyle,
    this.fileUploadStyle,
    this.tagInputStyle,
    this.checkboxGroupStyle,
    this.multiSelectStyle,
    this.inputGroupStyle,
    this.bannerStyle,
    this.skeletonStyle,
    this.statusViewStyle,
    this.spinnerStyle,
    this.refreshStyle,
    this.badgeStyle,
    this.avatarStyle,
    this.mediaStyle,
    this.dividerStyle,
    this.descriptionListStyle,
    this.sectionHeaderStyle,
    this.chatBubbleStyle,
    this.fabStyle,
    this.disclosureStyle,
    this.accordionStyle,
    this.listGroupStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.textContextMenuStyle,
    // Row B parts (HG3).
    this.chartStyle,
    this.donutChartStyle,
    this.gaugeStyle,
    this.heatmapStyle,
    this.statStyle,
    this.calendarStyle,
    this.datePickerStyle,
    this.timeFieldStyle,
    this.rangeSliderStyle,
    this.ratingStyle,
    this.meterStyle,
    this.carouselStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.rulerPickerStyle,
    this.dialPickerStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.treeViewStyle,
    this.timelineStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
  });

  /// The projection in a dark room: light of [hue] at [chroma] (cyan by
  /// default), or [colors] whole.
  factory HologramThemeData.night({
    HologramColors? colors,
    double hue = HologramColors.defaultHue,
    double chroma = HologramColors.defaultChroma,
    HologramEffects effects = HologramEffects.calm,
    RawTypeface? typeface,
  }) {
    final c = colors ?? HologramColors.night(hue: hue, chroma: chroma);
    return HologramThemeData(
      colors: c,
      textTheme: HologramTextTheme.from(c, typeface: typeface),
      effects: effects,
    );
  }

  /// The projection drawn on a lit table: lines in [hue]'s deep ink, planes
  /// a pale film, and dense light (the main action, a checked box, a
  /// switch's track) a vivid body with dark words on it.
  factory HologramThemeData.day({
    HologramColors? colors,
    double hue = HologramColors.defaultHue,
    double chroma = HologramColors.defaultChroma,
    HologramEffects effects = HologramEffects.calm,
    RawTypeface? typeface,
  }) {
    final c = colors ?? HologramColors.day(hue: hue, chroma: chroma);
    return HologramThemeData(
      colors: c,
      textTheme: HologramTextTheme.from(c, typeface: typeface),
      effects: effects,
    );
  }

  /// The colours.
  final HologramColors colors;

  /// The type.
  final HologramTextTheme textTheme;

  /// How much of the projection shows ([HologramEffects.calm] by default).
  final HologramEffects effects;

  /// The motion tokens.
  final HologramMotion motion;

  /// A control's height: a button, a field, a select (40).
  final double controlHeight;

  /// A control's corner radius (10).
  final double controlRadius;

  /// A card's, a menu's or a dialog's corner radius (14).
  final double panelRadius;

  /// The least a part takes a tap over, for a finger and for a pointer:
  /// [defaultTapTargets] unless given. [HologramTheme] declares them round
  /// its subtree unless a `RawTapTargetScope` above it declares the app's
  /// own.
  final RawTapTargets tapTargets;

  /// Hologram's minimum tap targets: 32 by 32 for a finger, the height of
  /// its menu bar, and 24 by 24 for a pointer. A part drawn smaller (a
  /// checkbox's box, a page dot, a field's key, a chip's cross) takes a tap
  /// over that much round its face; a part drawn at least that size keeps
  /// its size and spacing. An app raises them to a platform's guideline
  /// round its app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: HologramApp(...))
  /// ```
  static const RawTapTargets defaultTapTargets = RawTapTargets(
    touch: Size.square(32),
  );

  /// The glyphs parts draw by role: Lucide's by default ([lucide]).
  final RawGlyphs glyphs;

  /// An app's own tokens on Hologram's theme, found by type ([extension]).
  final RawThemeExtensions extensions;

  /// How each kind of part relates to the piece of light it is built in
  /// ([HologramMerge]): every part builds with its route unless given. A
  /// [HologramMergeScope] stands over it.
  ///
  /// ```dart
  /// HologramThemeData.night().copyWith(
  ///   merges: const HologramMerges(byKind: {HologramDialog: HologramMerge.separate}),
  /// )
  /// ```
  final HologramMerges merges;

  /// The app's extension of type [T] on this theme, or null.
  T? extension<T>() => extensions.get<T>();

  /// Hologram's glyphs: Lucide's, by role.
  static const RawGlyphs lucide = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.arrowLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.chevronUp,
    RawGlyph.sortDescending: LucideIcons.chevronDown,
    RawGlyph.sortable: LucideIcons.chevronsUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
    HologramGlyph.empty: LucideIcons.inbox,
    HologramGlyph.image: LucideIcons.image,
  });

  /// `HologramButton`.
  final RawStyle? buttonStyle;

  /// `HologramButton.primary`.
  final RawStyle? primaryButtonStyle;

  /// `HologramButton.text`.
  final RawStyle? textButtonStyle;

  /// `HologramIconButton`.
  final RawStyle? iconButtonStyle;

  /// `HologramTextField`.
  final RawStyle? textFieldStyle;

  /// `HologramCheckbox`.
  final RawStyle? checkboxStyle;

  /// `HologramRadio`.
  final RawStyle? radioStyle;

  /// `HologramSwitch`.
  final RawStyle? switchStyle;

  /// `HologramSlider`.
  final RawStyle? sliderStyle;

  /// `HologramSelect`'s field.
  final RawStyle? selectStyle;

  /// `HologramMenu` and a select's list.
  final RawStyle? menuStyle;

  /// `HologramTabs`.
  final RawStyle? tabsStyle;

  /// `HologramChip`.
  final RawStyle? chipStyle;

  /// `HologramCard`.
  final RawStyle? cardStyle;

  /// `HologramListRow`.
  final RawStyle? listRowStyle;

  /// `HologramDialog`.
  final RawStyle? dialogStyle;

  /// `HologramToast`.
  final RawStyle? toastStyle;

  /// `HologramProgress`.
  final RawStyle? progressStyle;

  /// `HologramAppBar`.
  final RawStyle? appBarStyle;

  /// `HologramScaffold`, over [navigationStyle].
  final RawStyle? scaffoldStyle;

  /// `HologramNavigationBar` and `HologramNavigationRail`.
  final RawStyle? navigationStyle;

  /// `HologramBreadcrumb`.
  final RawStyle? breadcrumbStyle;

  /// `HologramPagination`.
  final RawStyle? paginationStyle;

  /// `HologramStepProgress`.
  final RawStyle? stepProgressStyle;

  /// `HologramPageDots`.
  final RawStyle? pageDotsStyle;

  /// `HologramMenuBar`.
  final RawStyle? menuBarStyle;

  /// `HologramCommandPalette`.
  final RawStyle? commandPaletteStyle;

  /// `HologramLink`.
  final RawStyle? linkStyle;

  /// `HologramKbd`.
  final RawStyle? kbdStyle;

  /// `HologramButtonGroup`.
  final RawStyle? buttonGroupStyle;

  /// `HologramToggleGroup`.
  final RawStyle? toggleGroupStyle;

  /// `HologramSegmentedButton`.
  final RawStyle? segmentedStyle;

  /// `HologramSplitButton`.
  final RawStyle? splitButtonStyle;

  /// `HologramToolbar`.
  final RawStyle? toolbarStyle;

  /// `HologramTooltip`.
  final RawStyle? tooltipStyle;

  /// `HologramPopover` and `HologramHoverCard`.
  final RawStyle? popoverStyle;

  /// `HologramSheet` and `HologramSideSheet`.
  final RawStyle? sheetStyle;

  /// `HologramActionSheet`.
  final RawStyle? actionSheetStyle;

  /// `HologramTour`.
  final RawStyle? tourStyle;

  /// `HologramOtpField`'s cells, over [textFieldStyle].
  final RawStyle? otpFieldStyle;

  /// `HologramNumberField`'s step keys.
  final RawStyle? numberFieldStyle;

  /// `HologramFileUpload`.
  final RawStyle? fileUploadStyle;

  /// `HologramTagInput`.
  final RawStyle? tagInputStyle;

  /// `HologramCheckboxGroup`.
  final RawStyle? checkboxGroupStyle;

  /// `HologramMultiSelect`.
  final RawStyle? multiSelectStyle;

  /// `HologramInputGroup`.
  final RawStyle? inputGroupStyle;

  /// The banner's: `sideColor`, `padding`.
  final RawStyle? bannerStyle;

  /// The skeleton's: `backgroundColor` (its plane), `foregroundColor` (the scan).
  final RawStyle? skeletonStyle;

  /// The status view's: `foregroundColor`, `iconColor`, `padding`, `textStyle`.
  final RawStyle? statusViewStyle;

  /// The spinner's: `sideColor` (its light), `minimumSize` (its size).
  final RawStyle? spinnerStyle;

  /// The pull-to-refresh disc's: `sideColor`.
  final RawStyle? refreshStyle;

  /// The badge's: `sideColor`, `foregroundColor`.
  final RawStyle? badgeStyle;

  /// The avatar's: `sideColor`, `foregroundColor`.
  final RawStyle? avatarStyle;

  /// The media frame's: `sideColor`, `padding`.
  final RawStyle? mediaStyle;

  /// The divider's: `sideColor`.
  final RawStyle? dividerStyle;

  /// The description list's: `sideColor` (its rules), `textStyle`.
  final RawStyle? descriptionListStyle;

  /// The section header's: `foregroundColor`, `sideColor`, `textStyle`.
  final RawStyle? sectionHeaderStyle;

  /// The chat bubble's: `sideColor`, `foregroundColor`, `padding`.
  final RawStyle? chatBubbleStyle;

  /// The floating button's: `sideColor`, `minimumSize`.
  final RawStyle? fabStyle;

  /// The disclosure's heading: `foregroundColor`, `padding`, `textStyle`.
  final RawStyle? disclosureStyle;

  /// The accordion's frame: `sideColor`.
  final RawStyle? accordionStyle;

  /// The list group's frame: `sideColor`.
  final RawStyle? listGroupStyle;

  /// The scroll area's thumb: `sideColor`.
  final RawStyle? scrollAreaStyle;

  /// The split view's divider: `sideColor`.
  final RawStyle? splitViewStyle;

  /// The text selection menu's panel and rows.
  final RawStyle? textContextMenuStyle;
  // Row B parts (HG3).

  /// `HologramLineChart`, `HologramAreaChart`, `HologramBarChart` and
  /// `HologramScatterChart`.
  final RawStyle? chartStyle;

  /// `HologramDonutChart`.
  final RawStyle? donutChartStyle;

  /// `HologramGauge`.
  final RawStyle? gaugeStyle;

  /// `HologramHeatmap`.
  final RawStyle? heatmapStyle;

  /// `HologramStat`.
  final RawStyle? statStyle;

  /// `HologramCalendar`, and the calendars the date pickers open.
  final RawStyle? calendarStyle;

  /// `HologramDatePicker`, `HologramDateRangePicker` and
  /// `HologramDateTimePicker`.
  final RawStyle? datePickerStyle;

  /// `HologramTimeField`, and the time in a date-time picker.
  final RawStyle? timeFieldStyle;

  /// A range slider's overrides (HologramRangeSlider.style).
  final RawStyle? rangeSliderStyle;

  /// A rating's overrides (HologramRating.style).
  final RawStyle? ratingStyle;

  /// A meter's overrides (HologramMeter.style).
  final RawStyle? meterStyle;

  /// A carousel's overrides (HologramCarousel.style).
  final RawStyle? carouselStyle;

  /// A wheel picker's overrides (HologramWheelPicker.style).
  final RawStyle? wheelPickerStyle;

  /// A colour picker's overrides (HologramColorPicker.style).
  final RawStyle? colorPickerStyle;

  /// A ruler picker's overrides (HologramRulerPicker.style).
  final RawStyle? rulerPickerStyle;

  /// A dial picker's overrides (HologramDialPicker.style).
  final RawStyle? dialPickerStyle;

  /// A table's overrides (HologramTable.style).
  final RawStyle? tableStyle;

  /// A data table's overrides (HologramDataTable.style).
  final RawStyle? dataTableStyle;

  /// A tree's overrides (HologramTreeView.style).
  final RawStyle? treeViewStyle;

  /// A timeline's overrides (HologramTimeline.style).
  final RawStyle? timelineStyle;

  /// A reorderable list's overrides (HologramReorderableList.style).
  final RawStyle? reorderableListStyle;

  /// A swipe row's overrides (HologramSwipeActions.style).
  final RawStyle? swipeActionsStyle;

  /// Whether this is the night theme.
  bool get isNight => colors.isNight;

  /// A copy with the values given changed.
  HologramThemeData copyWith({
    HologramColors? colors,
    HologramTextTheme? textTheme,
    HologramEffects? effects,
    HologramMotion? motion,
    double? controlHeight,
    double? controlRadius,
    double? panelRadius,
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    HologramMerges? merges,
    RawStyle? buttonStyle,
    RawStyle? primaryButtonStyle,
    RawStyle? textButtonStyle,
    RawStyle? iconButtonStyle,
    RawStyle? textFieldStyle,
    RawStyle? checkboxStyle,
    RawStyle? radioStyle,
    RawStyle? switchStyle,
    RawStyle? sliderStyle,
    RawStyle? selectStyle,
    RawStyle? menuStyle,
    RawStyle? tabsStyle,
    RawStyle? chipStyle,
    RawStyle? cardStyle,
    RawStyle? listRowStyle,
    RawStyle? dialogStyle,
    RawStyle? toastStyle,
    RawStyle? progressStyle,
    RawStyle? appBarStyle,
    RawStyle? scaffoldStyle,
    RawStyle? navigationStyle,
    RawStyle? breadcrumbStyle,
    RawStyle? paginationStyle,
    RawStyle? stepProgressStyle,
    RawStyle? pageDotsStyle,
    RawStyle? menuBarStyle,
    RawStyle? commandPaletteStyle,
    RawStyle? linkStyle,
    RawStyle? kbdStyle,
    RawStyle? buttonGroupStyle,
    RawStyle? toggleGroupStyle,
    RawStyle? segmentedStyle,
    RawStyle? splitButtonStyle,
    RawStyle? toolbarStyle,
    RawStyle? tooltipStyle,
    RawStyle? popoverStyle,
    RawStyle? sheetStyle,
    RawStyle? actionSheetStyle,
    RawStyle? tourStyle,
    RawStyle? otpFieldStyle,
    RawStyle? numberFieldStyle,
    RawStyle? fileUploadStyle,
    RawStyle? tagInputStyle,
    RawStyle? checkboxGroupStyle,
    RawStyle? multiSelectStyle,
    RawStyle? inputGroupStyle,
    RawStyle? bannerStyle,
    RawStyle? skeletonStyle,
    RawStyle? statusViewStyle,
    RawStyle? spinnerStyle,
    RawStyle? refreshStyle,
    RawStyle? badgeStyle,
    RawStyle? avatarStyle,
    RawStyle? mediaStyle,
    RawStyle? dividerStyle,
    RawStyle? descriptionListStyle,
    RawStyle? sectionHeaderStyle,
    RawStyle? chatBubbleStyle,
    RawStyle? fabStyle,
    RawStyle? disclosureStyle,
    RawStyle? accordionStyle,
    RawStyle? listGroupStyle,
    RawStyle? scrollAreaStyle,
    RawStyle? splitViewStyle,
    RawStyle? textContextMenuStyle,
    // Row B parts (HG3).
    RawStyle? chartStyle,
    RawStyle? donutChartStyle,
    RawStyle? gaugeStyle,
    RawStyle? heatmapStyle,
    RawStyle? statStyle,
    RawStyle? calendarStyle,
    RawStyle? datePickerStyle,
    RawStyle? timeFieldStyle,
    RawStyle? rangeSliderStyle,
    RawStyle? ratingStyle,
    RawStyle? meterStyle,
    RawStyle? carouselStyle,
    RawStyle? wheelPickerStyle,
    RawStyle? colorPickerStyle,
    RawStyle? rulerPickerStyle,
    RawStyle? dialPickerStyle,
    RawStyle? tableStyle,
    RawStyle? dataTableStyle,
    RawStyle? treeViewStyle,
    RawStyle? timelineStyle,
    RawStyle? reorderableListStyle,
    RawStyle? swipeActionsStyle,
  }) => HologramThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? this.textTheme,
    effects: effects ?? this.effects,
    motion: motion ?? this.motion,
    controlHeight: controlHeight ?? this.controlHeight,
    controlRadius: controlRadius ?? this.controlRadius,
    panelRadius: panelRadius ?? this.panelRadius,
    tapTargets: tapTargets ?? this.tapTargets,
    glyphs: glyphs ?? this.glyphs,
    extensions: extensions ?? this.extensions,
    merges: merges ?? this.merges,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    tabsStyle: tabsStyle ?? this.tabsStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listRowStyle: listRowStyle ?? this.listRowStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    tourStyle: tourStyle ?? this.tourStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    checkboxGroupStyle: checkboxGroupStyle ?? this.checkboxGroupStyle,
    multiSelectStyle: multiSelectStyle ?? this.multiSelectStyle,
    inputGroupStyle: inputGroupStyle ?? this.inputGroupStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    refreshStyle: refreshStyle ?? this.refreshStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    fabStyle: fabStyle ?? this.fabStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    accordionStyle: accordionStyle ?? this.accordionStyle,
    listGroupStyle: listGroupStyle ?? this.listGroupStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    textContextMenuStyle: textContextMenuStyle ?? this.textContextMenuStyle,
    // Row B parts (HG3).
    chartStyle: chartStyle ?? this.chartStyle,
    donutChartStyle: donutChartStyle ?? this.donutChartStyle,
    gaugeStyle: gaugeStyle ?? this.gaugeStyle,
    heatmapStyle: heatmapStyle ?? this.heatmapStyle,
    statStyle: statStyle ?? this.statStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
    rangeSliderStyle: rangeSliderStyle ?? this.rangeSliderStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    rulerPickerStyle: rulerPickerStyle ?? this.rulerPickerStyle,
    dialPickerStyle: dialPickerStyle ?? this.dialPickerStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    treeViewStyle: treeViewStyle ?? this.treeViewStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
  );

  /// Between [a] and [b]: colours, effects, type and sizes blend; the rest
  /// switches at the middle.
  static HologramThemeData lerp(
    HologramThemeData a,
    HologramThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    double l(double x, double y) => lerpDouble(x, y, t)!;
    RawStyle? s(RawStyle? x, RawStyle? y) => RawStyle.lerp(x, y, t);
    return HologramThemeData(
      colors: HologramColors.lerp(a.colors, b.colors, t),
      textTheme: HologramTextTheme.lerp(a.textTheme, b.textTheme, t),
      effects: HologramEffects.lerp(a.effects, b.effects, t),
      motion: near.motion,
      controlHeight: l(a.controlHeight, b.controlHeight),
      controlRadius: l(a.controlRadius, b.controlRadius),
      panelRadius: l(a.panelRadius, b.panelRadius),
      tapTargets: near.tapTargets,
      glyphs: near.glyphs,
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      merges: t < 0.5 ? a.merges : b.merges,
      buttonStyle: s(a.buttonStyle, b.buttonStyle),
      primaryButtonStyle: s(a.primaryButtonStyle, b.primaryButtonStyle),
      textButtonStyle: s(a.textButtonStyle, b.textButtonStyle),
      iconButtonStyle: s(a.iconButtonStyle, b.iconButtonStyle),
      textFieldStyle: s(a.textFieldStyle, b.textFieldStyle),
      checkboxStyle: s(a.checkboxStyle, b.checkboxStyle),
      radioStyle: s(a.radioStyle, b.radioStyle),
      switchStyle: s(a.switchStyle, b.switchStyle),
      sliderStyle: s(a.sliderStyle, b.sliderStyle),
      selectStyle: s(a.selectStyle, b.selectStyle),
      menuStyle: s(a.menuStyle, b.menuStyle),
      tabsStyle: s(a.tabsStyle, b.tabsStyle),
      chipStyle: s(a.chipStyle, b.chipStyle),
      cardStyle: s(a.cardStyle, b.cardStyle),
      listRowStyle: s(a.listRowStyle, b.listRowStyle),
      dialogStyle: s(a.dialogStyle, b.dialogStyle),
      toastStyle: s(a.toastStyle, b.toastStyle),
      progressStyle: s(a.progressStyle, b.progressStyle),
      appBarStyle: s(a.appBarStyle, b.appBarStyle),
      scaffoldStyle: s(a.scaffoldStyle, b.scaffoldStyle),
      navigationStyle: s(a.navigationStyle, b.navigationStyle),
      breadcrumbStyle: s(a.breadcrumbStyle, b.breadcrumbStyle),
      paginationStyle: s(a.paginationStyle, b.paginationStyle),
      stepProgressStyle: s(a.stepProgressStyle, b.stepProgressStyle),
      pageDotsStyle: s(a.pageDotsStyle, b.pageDotsStyle),
      menuBarStyle: s(a.menuBarStyle, b.menuBarStyle),
      commandPaletteStyle: s(a.commandPaletteStyle, b.commandPaletteStyle),
      linkStyle: s(a.linkStyle, b.linkStyle),
      kbdStyle: s(a.kbdStyle, b.kbdStyle),
      buttonGroupStyle: s(a.buttonGroupStyle, b.buttonGroupStyle),
      toggleGroupStyle: s(a.toggleGroupStyle, b.toggleGroupStyle),
      segmentedStyle: s(a.segmentedStyle, b.segmentedStyle),
      splitButtonStyle: s(a.splitButtonStyle, b.splitButtonStyle),
      toolbarStyle: s(a.toolbarStyle, b.toolbarStyle),
      tooltipStyle: s(a.tooltipStyle, b.tooltipStyle),
      popoverStyle: s(a.popoverStyle, b.popoverStyle),
      sheetStyle: s(a.sheetStyle, b.sheetStyle),
      actionSheetStyle: s(a.actionSheetStyle, b.actionSheetStyle),
      tourStyle: s(a.tourStyle, b.tourStyle),
      otpFieldStyle: s(a.otpFieldStyle, b.otpFieldStyle),
      numberFieldStyle: s(a.numberFieldStyle, b.numberFieldStyle),
      fileUploadStyle: s(a.fileUploadStyle, b.fileUploadStyle),
      tagInputStyle: s(a.tagInputStyle, b.tagInputStyle),
      checkboxGroupStyle: s(a.checkboxGroupStyle, b.checkboxGroupStyle),
      multiSelectStyle: s(a.multiSelectStyle, b.multiSelectStyle),
      inputGroupStyle: s(a.inputGroupStyle, b.inputGroupStyle),
      bannerStyle: s(a.bannerStyle, b.bannerStyle),
      skeletonStyle: s(a.skeletonStyle, b.skeletonStyle),
      statusViewStyle: s(a.statusViewStyle, b.statusViewStyle),
      spinnerStyle: s(a.spinnerStyle, b.spinnerStyle),
      refreshStyle: s(a.refreshStyle, b.refreshStyle),
      badgeStyle: s(a.badgeStyle, b.badgeStyle),
      avatarStyle: s(a.avatarStyle, b.avatarStyle),
      mediaStyle: s(a.mediaStyle, b.mediaStyle),
      dividerStyle: s(a.dividerStyle, b.dividerStyle),
      descriptionListStyle: s(a.descriptionListStyle, b.descriptionListStyle),
      sectionHeaderStyle: s(a.sectionHeaderStyle, b.sectionHeaderStyle),
      chatBubbleStyle: s(a.chatBubbleStyle, b.chatBubbleStyle),
      fabStyle: s(a.fabStyle, b.fabStyle),
      disclosureStyle: s(a.disclosureStyle, b.disclosureStyle),
      accordionStyle: s(a.accordionStyle, b.accordionStyle),
      listGroupStyle: s(a.listGroupStyle, b.listGroupStyle),
      scrollAreaStyle: s(a.scrollAreaStyle, b.scrollAreaStyle),
      splitViewStyle: s(a.splitViewStyle, b.splitViewStyle),
      textContextMenuStyle: s(a.textContextMenuStyle, b.textContextMenuStyle),
      // Row B parts (HG3).
      chartStyle: s(a.chartStyle, b.chartStyle),
      donutChartStyle: s(a.donutChartStyle, b.donutChartStyle),
      gaugeStyle: s(a.gaugeStyle, b.gaugeStyle),
      heatmapStyle: s(a.heatmapStyle, b.heatmapStyle),
      statStyle: s(a.statStyle, b.statStyle),
      calendarStyle: s(a.calendarStyle, b.calendarStyle),
      datePickerStyle: s(a.datePickerStyle, b.datePickerStyle),
      timeFieldStyle: s(a.timeFieldStyle, b.timeFieldStyle),
      rangeSliderStyle: s(a.rangeSliderStyle, b.rangeSliderStyle),
      ratingStyle: s(a.ratingStyle, b.ratingStyle),
      meterStyle: s(a.meterStyle, b.meterStyle),
      carouselStyle: s(a.carouselStyle, b.carouselStyle),
      wheelPickerStyle: s(a.wheelPickerStyle, b.wheelPickerStyle),
      colorPickerStyle: s(a.colorPickerStyle, b.colorPickerStyle),
      rulerPickerStyle: s(a.rulerPickerStyle, b.rulerPickerStyle),
      dialPickerStyle: s(a.dialPickerStyle, b.dialPickerStyle),
      tableStyle: s(a.tableStyle, b.tableStyle),
      dataTableStyle: s(a.dataTableStyle, b.dataTableStyle),
      treeViewStyle: s(a.treeViewStyle, b.treeViewStyle),
      timelineStyle: s(a.timelineStyle, b.timelineStyle),
      reorderableListStyle: s(a.reorderableListStyle, b.reorderableListStyle),
      swipeActionsStyle: s(a.swipeActionsStyle, b.swipeActionsStyle),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HologramThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.effects == effects &&
      other.motion == motion &&
      other.controlHeight == controlHeight &&
      other.controlRadius == controlRadius &&
      other.panelRadius == panelRadius &&
      other.tapTargets == tapTargets &&
      other.glyphs == glyphs &&
      other.extensions == extensions &&
      other.merges == merges &&
      other.buttonStyle == buttonStyle &&
      other.primaryButtonStyle == primaryButtonStyle &&
      other.textButtonStyle == textButtonStyle &&
      other.iconButtonStyle == iconButtonStyle &&
      other.textFieldStyle == textFieldStyle &&
      other.checkboxStyle == checkboxStyle &&
      other.radioStyle == radioStyle &&
      other.switchStyle == switchStyle &&
      other.sliderStyle == sliderStyle &&
      other.selectStyle == selectStyle &&
      other.menuStyle == menuStyle &&
      other.tabsStyle == tabsStyle &&
      other.chipStyle == chipStyle &&
      other.cardStyle == cardStyle &&
      other.listRowStyle == listRowStyle &&
      other.dialogStyle == dialogStyle &&
      other.toastStyle == toastStyle &&
      other.progressStyle == progressStyle &&
      other.appBarStyle == appBarStyle &&
      other.scaffoldStyle == scaffoldStyle &&
      other.navigationStyle == navigationStyle &&
      other.breadcrumbStyle == breadcrumbStyle &&
      other.paginationStyle == paginationStyle &&
      other.stepProgressStyle == stepProgressStyle &&
      other.pageDotsStyle == pageDotsStyle &&
      other.menuBarStyle == menuBarStyle &&
      other.commandPaletteStyle == commandPaletteStyle &&
      other.linkStyle == linkStyle &&
      other.kbdStyle == kbdStyle &&
      other.buttonGroupStyle == buttonGroupStyle &&
      other.toggleGroupStyle == toggleGroupStyle &&
      other.segmentedStyle == segmentedStyle &&
      other.splitButtonStyle == splitButtonStyle &&
      other.toolbarStyle == toolbarStyle &&
      other.tooltipStyle == tooltipStyle &&
      other.popoverStyle == popoverStyle &&
      other.sheetStyle == sheetStyle &&
      other.actionSheetStyle == actionSheetStyle &&
      other.tourStyle == tourStyle &&
      other.otpFieldStyle == otpFieldStyle &&
      other.numberFieldStyle == numberFieldStyle &&
      other.fileUploadStyle == fileUploadStyle &&
      other.tagInputStyle == tagInputStyle &&
      other.checkboxGroupStyle == checkboxGroupStyle &&
      other.multiSelectStyle == multiSelectStyle &&
      other.inputGroupStyle == inputGroupStyle &&
      other.bannerStyle == bannerStyle &&
      other.skeletonStyle == skeletonStyle &&
      other.statusViewStyle == statusViewStyle &&
      other.spinnerStyle == spinnerStyle &&
      other.refreshStyle == refreshStyle &&
      other.badgeStyle == badgeStyle &&
      other.avatarStyle == avatarStyle &&
      other.mediaStyle == mediaStyle &&
      other.dividerStyle == dividerStyle &&
      other.descriptionListStyle == descriptionListStyle &&
      other.sectionHeaderStyle == sectionHeaderStyle &&
      other.chatBubbleStyle == chatBubbleStyle &&
      other.fabStyle == fabStyle &&
      other.disclosureStyle == disclosureStyle &&
      other.accordionStyle == accordionStyle &&
      other.listGroupStyle == listGroupStyle &&
      other.scrollAreaStyle == scrollAreaStyle &&
      other.splitViewStyle == splitViewStyle &&
      other.textContextMenuStyle == textContextMenuStyle &&
      // Row B parts (HG3).
      other.chartStyle == chartStyle &&
      other.donutChartStyle == donutChartStyle &&
      other.gaugeStyle == gaugeStyle &&
      other.heatmapStyle == heatmapStyle &&
      other.statStyle == statStyle &&
      other.calendarStyle == calendarStyle &&
      other.datePickerStyle == datePickerStyle &&
      other.timeFieldStyle == timeFieldStyle &&
      other.rangeSliderStyle == rangeSliderStyle &&
      other.ratingStyle == ratingStyle &&
      other.meterStyle == meterStyle &&
      other.carouselStyle == carouselStyle &&
      other.wheelPickerStyle == wheelPickerStyle &&
      other.colorPickerStyle == colorPickerStyle &&
      other.rulerPickerStyle == rulerPickerStyle &&
      other.dialPickerStyle == dialPickerStyle &&
      other.tableStyle == tableStyle &&
      other.dataTableStyle == dataTableStyle &&
      other.treeViewStyle == treeViewStyle &&
      other.timelineStyle == timelineStyle &&
      other.reorderableListStyle == reorderableListStyle &&
      other.swipeActionsStyle == swipeActionsStyle;

  @override
  int get hashCode => Object.hashAll([
    colors,
    textTheme,
    effects,
    motion,
    controlHeight,
    controlRadius,
    panelRadius,
    tapTargets,
    glyphs,
    extensions,
    merges,
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    sliderStyle,
    selectStyle,
    menuStyle,
    tabsStyle,
    chipStyle,
    cardStyle,
    listRowStyle,
    dialogStyle,
    toastStyle,
    progressStyle,
    appBarStyle,
    scaffoldStyle,
    navigationStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    linkStyle,
    kbdStyle,
    buttonGroupStyle,
    toggleGroupStyle,
    segmentedStyle,
    splitButtonStyle,
    toolbarStyle,
    tooltipStyle,
    popoverStyle,
    sheetStyle,
    actionSheetStyle,
    tourStyle,
    otpFieldStyle,
    numberFieldStyle,
    fileUploadStyle,
    tagInputStyle,
    checkboxGroupStyle,
    multiSelectStyle,
    inputGroupStyle,
    bannerStyle,
    skeletonStyle,
    statusViewStyle,
    spinnerStyle,
    refreshStyle,
    badgeStyle,
    avatarStyle,
    mediaStyle,
    dividerStyle,
    descriptionListStyle,
    sectionHeaderStyle,
    chatBubbleStyle,
    fabStyle,
    disclosureStyle,
    accordionStyle,
    listGroupStyle,
    scrollAreaStyle,
    splitViewStyle,
    textContextMenuStyle,
    // Row B parts (HG3).
    chartStyle,
    donutChartStyle,
    gaugeStyle,
    heatmapStyle,
    statStyle,
    calendarStyle,
    datePickerStyle,
    timeFieldStyle,
    rangeSliderStyle,
    ratingStyle,
    meterStyle,
    carouselStyle,
    wheelPickerStyle,
    colorPickerStyle,
    rulerPickerStyle,
    dialPickerStyle,
    tableStyle,
    dataTableStyle,
    treeViewStyle,
    timelineStyle,
    reorderableListStyle,
    swipeActionsStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HologramColors>('colors', colors))
      ..add(DiagnosticsProperty<HologramEffects>('effects', effects))
      ..add(DoubleProperty('controlHeight', controlHeight, defaultValue: 40))
      ..add(DoubleProperty('controlRadius', controlRadius, defaultValue: 10))
      ..add(DoubleProperty('panelRadius', panelRadius, defaultValue: 14))
      ..add(
        DiagnosticsProperty<HologramMerges>(
          'merges',
          merges,
          defaultValue: const HologramMerges(),
        ),
      );
  }
}

/// Gives a subtree Hologram's theme, with ui_core's tap targets, spacing and
/// typeface, the words' colour and the selection's.
///
/// {@category Theme}
class HologramTheme extends StatelessWidget {
  /// Hologram in [data] for [child].
  const HologramTheme({super.key, required this.data, required this.child});

  /// The theme.
  final HologramThemeData data;

  /// What wears it.
  final Widget child;

  static final HologramThemeData _fallback = HologramThemeData.night();

  /// The theme above [context], or the night theme when there is none.
  static HologramThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static HologramThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedHologramTheme>()
      ?.theme
      .data;

  /// [glyph] as the theme above [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    Widget under = DefaultSelectionStyle(
      cursorColor: colors.light,
      selectionColor: colors.light.withValues(
        alpha: colors.isNight ? 0.34 : 0.24,
      ),
      child: IconTheme(
        data: IconThemeData(color: colors.ink, size: 20),
        child: DefaultTextStyle(
          style: data.textTheme.body,
          child: RawTypefaceScope.merge(
            typefaces: [data.textTheme.typeface],
            child: child,
          ),
        ),
      ),
    );
    // Hologram's floors, unless the app declared its own.
    if (RawTapTargets.maybeOf(context) == null) {
      under = RawTapTargetScope(targets: data.tapTargets, child: under);
    }
    return _InheritedHologramTheme(
      theme: this,
      child: RawSpacingScope(spacing: RawSpacing.fallback, child: under),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HologramThemeData>('data', data));
  }
}

class _InheritedHologramTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedHologramTheme({required this.theme, required super.child});

  final HologramTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      HologramTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedHologramTheme old) =>
      theme.data != old.theme.data;
}

/// [HologramTheme] that moves to a new [data] (night to day, one hue to
/// another) in [HologramMotion.travel]; at once under Reduce Motion.
///
/// {@category Theme}
class AnimatedHologramTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedHologramTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final HologramThemeData data;

  /// What wears it.
  final Widget child;

  @override
  State<AnimatedHologramTheme> createState() => _AnimatedHologramThemeState();
}

class _AnimatedHologramThemeState extends State<AnimatedHologramTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late HologramThemeData _from = widget.data;
  late HologramThemeData _to = widget.data;
  Curve _curve = Curves.linear;

  @override
  void didUpdateWidget(AnimatedHologramTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = HologramThemeData.lerp(_from, _to, _curve.transform(_t.value));
    _to = widget.data;
    final mode = RawMotionScope.of(context);
    final travel = widget.data.motion.travel;
    _t.duration = RawMotion.durationOf(travel, mode: mode, effects: true);
    _curve = RawMotion.curveOf(travel, mode: mode, effects: true);
    if (_t.duration == Duration.zero) {
      _t.value = 1;
      return;
    }
    _t.forward(from: 0);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => HologramTheme(
      data: _t.value >= 1
          ? _to
          : HologramThemeData.lerp(_from, _to, _curve.transform(_t.value)),
      child: child!,
    ),
    child: widget.child,
  );
}
