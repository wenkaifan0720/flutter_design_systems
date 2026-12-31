import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'effects.dart';
import 'merge.dart';
import 'text_theme.dart';

/// Hologram's animations.
///
/// With Reduce Motion they are short fades.
///
/// {@category Theme}
@immutable
class HologramMotion with Diagnosticable {
  /// The animations, each of which can be replaced.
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

  /// Hologram's animations.
  static const HologramMotion standard = HologramMotion();

  /// No animations.
  static const HologramMotion off = HologramMotion(
    state: RawMotion.none,
    toggle: RawMotion.none,
    materialize: RawMotion.none,
    travel: RawMotion.none,
  );

  /// A change of a state, such as a press or a selection: 150 ms.
  final RawMotion state;

  /// The knob of a switch and the tick of a checkbox: 180 ms.
  final RawMotion toggle;

  /// A dialog, a menu, a sheet or a toast that appears, 210 ms, or goes, 160
  /// ms.
  final RawMotion materialize;

  /// A change of the theme and most movements in a component, such as a row
  /// that moves: 240 ms.
  final RawMotion travel;

  /// A copy with the given values replaced.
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

/// Names for icons that ui_core doesn't have.
///
/// {@category Theme}
abstract final class HologramGlyph {
  /// Nothing here yet, as for an empty list.
  static const RawGlyph empty = RawGlyph('hologram.empty');

  /// A picture that isn't loaded.
  static const RawGlyph image = RawGlyph('hologram.image');
}

/// How close Hologram's controls are.
///
/// {@category Theme}
typedef HologramDensity = RawDensity;

/// Hologram's theme: its colours, effects, text styles, animations, and the
/// style of each component.
///
/// Make one with [HologramThemeData.dark] or [HologramThemeData.light], from a
/// hue and a chroma or from your own [HologramColors].
///
/// A component's own style comes before the one in the theme. Every style can
/// also hold effects of its own ([HologramEffects.asStyle]).
///
/// ```dart
/// HologramApp(
///   theme: HologramThemeData.light(),
///   darkTheme: HologramThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class HologramThemeData with Diagnosticable {
  /// A theme with these values.
  const HologramThemeData({
    required this.colors,
    required this.textTheme,
    this.effects = HologramEffects.calm,
    this.motion = HologramMotion.standard,
    this.controlHeight = 40,
    this.density = HologramDensity.standard,
    this.controlRadius = 10,
    this.panelRadius = 14,
    this.fullMaxRadius,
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
    @Deprecated(
      'A checkbox group uses checkboxStyle. This has no effect. '
      'This was deprecated in hologram_ui 5.11.0 and goes in 6.0.',
    )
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
    this.swapStyle,
    this.animatedRowsStyle,
    this.counterStyle,
    this.arrivingTextStyle,
    this.followEndStyle,
    this.workMarkStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.confirmStyle,
    this.mentionsStyle,
    this.imageViewerStyle,
    this.boardStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
  });

  /// The theme for dark mode, with an accent colour of this [hue] and [chroma],
  /// or with your own [colors].
  factory HologramThemeData.dark({
    HologramColors? colors,
    double hue = HologramColors.defaultHue,
    double chroma = HologramColors.defaultChroma,
    HologramEffects effects = HologramEffects.calm,
    RawTypeface? typeface,
  }) {
    final c = colors ?? HologramColors.dark(hue: hue, chroma: chroma);
    return HologramThemeData(
      colors: c,
      textTheme: HologramTextTheme.from(c, typeface: typeface),
      effects: effects,
    );
  }

  /// The theme for light mode, with an accent colour of this [hue] and
  /// [chroma], or with your own [colors].
  factory HologramThemeData.light({
    HologramColors? colors,
    double hue = HologramColors.defaultHue,
    double chroma = HologramColors.defaultChroma,
    HologramEffects effects = HologramEffects.calm,
    RawTypeface? typeface,
  }) {
    final c = colors ?? HologramColors.light(hue: hue, chroma: chroma);
    return HologramThemeData(
      colors: c,
      textTheme: HologramTextTheme.from(c, typeface: typeface),
      effects: effects,
    );
  }

  /// The old name of [HologramThemeData.dark].
  @Deprecated(
    'Use HologramThemeData.dark. This was deprecated after hologram_ui 5.1.3.',
  )
  factory HologramThemeData.night({
    HologramColors? colors,
    double hue,
    double chroma,
    HologramEffects effects,
    RawTypeface? typeface,
  }) = HologramThemeData.dark;

  /// The old name of [HologramThemeData.light].
  @Deprecated(
    'Use HologramThemeData.light. This was deprecated after hologram_ui 5.1.3.',
  )
  factory HologramThemeData.day({
    HologramColors? colors,
    double hue,
    double chroma,
    HologramEffects effects,
    RawTypeface? typeface,
  }) = HologramThemeData.light;

  /// The colours.
  final HologramColors colors;

  /// The text styles.
  final HologramTextTheme textTheme;

  /// How strong the effects are.
  final HologramEffects effects;

  /// The animations.
  final HologramMotion motion;

  /// The height of a button, a text field or a select: 40.
  final double controlHeight;

  /// How close the controls and rows are. One step down makes them 4 lower and
  /// takes 2 from the padding at each side. [HologramDensity.compact] suits a
  /// desktop app with a mouse. A size or padding in a style stays as it is, and
  /// so do tap targets.
  final HologramDensity density;

  /// The corner radius of the controls: 10. That of small things, such as a row
  /// of a menu, a tab or a checkbox, changes with it.
  final double controlRadius;

  /// The corner radius of cards, menus and dialogs: 14.
  final double panelRadius;

  /// The largest corner radius of what has round ends: chips, badges, icon
  /// buttons, tags in a field and the slide to confirm. Null leaves the ends
  /// round.
  ///
  /// With a small number they look like the other components:
  ///
  /// ```dart
  /// HologramThemeData.dark().copyWith(controlRadius: 3, panelRadius: 4, fullMaxRadius: 7)
  /// ```
  final double? fullMaxRadius;

  /// The smallest tap targets, for a finger and for the pointer. A
  /// `RawTapTargetScope` above the theme comes before it.
  final RawTapTargets tapTargets;

  /// Hologram's smallest tap targets: 32 by 32 for a finger and 24 by 24 for
  /// the pointer.
  ///
  /// Something smaller, such as a checkbox or a dot of a carousel, can be
  /// tapped that far round it. An app can ask for larger ones, as those of
  /// Android:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: HologramApp(home: home))
  /// ```
  static const RawTapTargets defaultTapTargets = RawTapTargets(
    touch: Size.square(32),
  );

  /// The icons that components use, by their names: those of Lucide by default.
  final RawGlyphs glyphs;

  /// Your own values in the theme, found by their type with [extension].
  final RawThemeExtensions extensions;

  /// Whether dialogs and command palettes appear with their route
  /// ([HologramMerge]), for all or by type. A [HologramMergeScope] comes before
  /// it.
  ///
  /// ```dart
  /// HologramThemeData.dark().copyWith(
  ///   merges: const HologramMerges(byKind: {HologramDialog: HologramMerge.separate}),
  /// )
  /// ```
  final HologramMerges merges;

  /// Your own value of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// The icons of Lucide, by their names.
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

  /// The style of `HologramButton`.
  final RawStyle? buttonStyle;

  /// The style of `HologramButton.primary`.
  final RawStyle? primaryButtonStyle;

  /// The style of `HologramButton.text`.
  final RawStyle? textButtonStyle;

  /// The style of `HologramIconButton`.
  final RawStyle? iconButtonStyle;

  /// The style of `HologramTextField`. The code field, the tag field, the
  /// multi-select and the input group use it too, after their own.
  final RawStyle? textFieldStyle;

  /// The style of `HologramCheckbox`.
  final RawStyle? checkboxStyle;

  /// The style of `HologramRadioGroup`.
  final RawStyle? radioStyle;

  /// The style of `HologramSwitch`.
  final RawStyle? switchStyle;

  /// The style of `HologramSlider`.
  final RawStyle? sliderStyle;

  /// The style of the field of `HologramSelect`.
  final RawStyle? selectStyle;

  /// The style of `HologramMenu` and of all lists that open from a field, such
  /// as that of a select or a combobox.
  final RawStyle? menuStyle;

  /// The style of `HologramTabs`.
  final RawStyle? tabsStyle;

  /// The style of `HologramChip`.
  final RawStyle? chipStyle;

  /// The style of `HologramCard`. `HologramCodeBlock` uses its `borderRadius`
  /// too, after [codeBlockStyle].
  final RawStyle? cardStyle;

  /// The style of `HologramListRow`.
  final RawStyle? listRowStyle;

  /// The style of `HologramDialog`.
  final RawStyle? dialogStyle;

  /// The style of toasts.
  final RawStyle? toastStyle;

  /// The style of `HologramProgress`.
  final RawStyle? progressStyle;

  /// The style of `HologramAppBar`.
  final RawStyle? appBarStyle;

  /// The style of `HologramScaffold`, before [navigationStyle].
  final RawStyle? scaffoldStyle;

  /// The style of `HologramNavigationBar` and `HologramNavigationRail`, also in
  /// a `HologramScaffold`.
  final RawStyle? navigationStyle;

  /// The style of `HologramBreadcrumb`.
  final RawStyle? breadcrumbStyle;

  /// The style of `HologramPagination`.
  final RawStyle? paginationStyle;

  /// The style of `HologramStepProgress`.
  final RawStyle? stepProgressStyle;

  /// The style of `HologramPageDots`.
  final RawStyle? pageDotsStyle;

  /// The style of `HologramMenuBar`.
  final RawStyle? menuBarStyle;

  /// The style of `HologramCommandPalette`.
  final RawStyle? commandPaletteStyle;

  /// The style of `HologramLink`.
  final RawStyle? linkStyle;

  /// The style of `HologramKbd`.
  final RawStyle? kbdStyle;

  /// The style of `HologramButtonGroup`.
  final RawStyle? buttonGroupStyle;

  /// The style of `HologramToggleGroup`.
  final RawStyle? toggleGroupStyle;

  /// The style of `HologramSegmentedButton`.
  final RawStyle? segmentedStyle;

  /// The style of `HologramSplitButton`.
  final RawStyle? splitButtonStyle;

  /// The style of `HologramToolbar`.
  final RawStyle? toolbarStyle;

  /// The style of `HologramTooltip`.
  final RawStyle? tooltipStyle;

  /// The style of `HologramPopover` and `HologramHoverCard`.
  final RawStyle? popoverStyle;

  /// The style of `HologramSheet` and `HologramSideSheet`.
  final RawStyle? sheetStyle;

  /// The style of `HologramActionSheet`.
  final RawStyle? actionSheetStyle;

  /// The style of `HologramTour`.
  final RawStyle? tourStyle;

  /// The style of the boxes of `HologramOtpField`, before [textFieldStyle].
  final RawStyle? otpFieldStyle;

  /// The style of the buttons in a `HologramNumberField`.
  final RawStyle? numberFieldStyle;

  /// The style of `HologramFileUpload`.
  final RawStyle? fileUploadStyle;

  /// The style of `HologramTagInput`, before [textFieldStyle].
  final RawStyle? tagInputStyle;

  /// For `HologramCheckboxGroup`, which doesn't use it. Its checkboxes use
  /// [checkboxStyle].
  @Deprecated(
    'A checkbox group uses checkboxStyle. This has no effect. '
    'This was deprecated in hologram_ui 5.11.0 and goes in 6.0.',
  )
  final RawStyle? checkboxGroupStyle;

  /// The style of `HologramMultiSelect`, before [textFieldStyle].
  final RawStyle? multiSelectStyle;

  /// The style of `HologramInputGroup`, before [textFieldStyle].
  final RawStyle? inputGroupStyle;

  /// The style of `HologramBanner`.
  final RawStyle? bannerStyle;

  /// The style of `HologramSkeleton`.
  final RawStyle? skeletonStyle;

  /// The style of `HologramStatusView`.
  final RawStyle? statusViewStyle;

  /// The style of `HologramSpinner`.
  final RawStyle? spinnerStyle;

  /// The style of `HologramRefreshIndicator`.
  final RawStyle? refreshStyle;

  /// The style of `HologramBadge`.
  final RawStyle? badgeStyle;

  /// The style of `HologramAvatar`.
  final RawStyle? avatarStyle;

  /// The style of `HologramMedia` and `HologramThumbnail`.
  final RawStyle? mediaStyle;

  /// The style of `HologramDivider`.
  final RawStyle? dividerStyle;

  /// The style of `HologramDescriptionList`.
  final RawStyle? descriptionListStyle;

  /// The style of `HologramSectionHeader`.
  final RawStyle? sectionHeaderStyle;

  /// The style of `HologramChatBubble`.
  final RawStyle? chatBubbleStyle;

  /// The style of `HologramFloatingButton`.
  final RawStyle? fabStyle;

  /// The style of `HologramDisclosure`.
  final RawStyle? disclosureStyle;

  /// The style of `HologramAccordion`.
  final RawStyle? accordionStyle;

  /// The style of `HologramListGroup`.
  final RawStyle? listGroupStyle;

  /// The style of `HologramScrollArea`.
  final RawStyle? scrollAreaStyle;

  /// The style of `HologramSplitView`.
  final RawStyle? splitViewStyle;

  /// The style of `HologramTextContextMenu`, the menu for selected text.
  final RawStyle? textContextMenuStyle;
  // Row B parts (HG3).

  /// The style of `HologramLineChart`, `HologramAreaChart`, `HologramBarChart`,
  /// `HologramScatterChart` and `HologramSparkline`.
  final RawStyle? chartStyle;

  /// The style of `HologramDonutChart`.
  final RawStyle? donutChartStyle;

  /// The style of `HologramGauge`.
  final RawStyle? gaugeStyle;

  /// The style of `HologramHeatmap`.
  final RawStyle? heatmapStyle;

  /// The style of `HologramStat`.
  final RawStyle? statStyle;

  /// The style of `HologramCalendar`, also in the date pickers.
  final RawStyle? calendarStyle;

  /// The style of the fields of `HologramDatePicker`, `HologramDateRangePicker`
  /// and `HologramDateTimePicker`.
  final RawStyle? datePickerStyle;

  /// The style of `HologramTimeField`, also below the calendar of a
  /// `HologramDateTimePicker`.
  final RawStyle? timeFieldStyle;

  /// The style of `HologramRangeSlider`.
  final RawStyle? rangeSliderStyle;

  /// The style of `HologramRating`.
  final RawStyle? ratingStyle;

  /// The style of `HologramMeter`.
  final RawStyle? meterStyle;

  /// The style of `HologramCarousel`.
  final RawStyle? carouselStyle;

  /// The style of `HologramWheelPicker`.
  final RawStyle? wheelPickerStyle;

  /// The style of `HologramColorPicker`.
  final RawStyle? colorPickerStyle;

  /// The style of `HologramRulerPicker`.
  final RawStyle? rulerPickerStyle;

  /// The style of `HologramDialPicker`.
  final RawStyle? dialPickerStyle;

  /// The style of `HologramTable`.
  final RawStyle? tableStyle;

  /// The style of `HologramDataTable`.
  final RawStyle? dataTableStyle;

  /// The style of `HologramTreeView`.
  final RawStyle? treeViewStyle;

  /// The style of `HologramTimeline`.
  final RawStyle? timelineStyle;

  /// The style of `HologramSwap`.
  final RawStyle? swapStyle;

  /// The style of `HologramAnimatedRows`.
  final RawStyle? animatedRowsStyle;

  /// The style of `HologramCounter`.
  final RawStyle? counterStyle;

  /// The style of `HologramArrivingText`.
  final RawStyle? arrivingTextStyle;

  /// The style of `HologramFollowEnd`.
  final RawStyle? followEndStyle;

  /// The style of `HologramWorkMark`.
  final RawStyle? workMarkStyle;

  /// The style of `HologramCodeBlock`.
  final RawStyle? codeBlockStyle;

  /// The style of `HologramSoundBars`.
  final RawStyle? soundBarsStyle;

  /// The style of `HologramSlideToConfirm` and `HologramHoldToConfirm`.
  final RawStyle? confirmStyle;

  /// The style of the list of `HologramMentions`, before [menuStyle].
  final RawStyle? mentionsStyle;

  /// The style of the buttons in the image viewer (`showHologramImageViewer`),
  /// as that of `HologramIconButton`.
  final RawStyle? imageViewerStyle;

  /// The style of the cards of `HologramBoard`.
  final RawStyle? boardStyle;

  /// The style of the items of `HologramReorderableList`.
  final RawStyle? reorderableListStyle;

  /// The style of the buttons of `HologramSwipeActions`.
  final RawStyle? swipeActionsStyle;

  /// Whether this is a theme for dark mode.
  bool get isDark => colors.isDark;

  /// The old name of [isDark].
  @Deprecated('Use isDark. This was deprecated after hologram_ui 5.1.3.')
  bool get isNight => isDark;

  /// A copy with the given values replaced. With new [colors] and no
  /// [textTheme], the text styles take the new colours.
  HologramThemeData copyWith({
    HologramColors? colors,
    HologramTextTheme? textTheme,
    HologramEffects? effects,
    HologramMotion? motion,
    double? controlHeight,
    HologramDensity? density,
    double? controlRadius,
    double? panelRadius,
    double? fullMaxRadius,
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
    @Deprecated(
      'A checkbox group uses checkboxStyle. This has no effect. '
      'This was deprecated in hologram_ui 5.11.0 and goes in 6.0.',
    )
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
    RawStyle? swapStyle,
    RawStyle? animatedRowsStyle,
    RawStyle? counterStyle,
    RawStyle? arrivingTextStyle,
    RawStyle? followEndStyle,
    RawStyle? workMarkStyle,
    RawStyle? codeBlockStyle,
    RawStyle? soundBarsStyle,
    RawStyle? confirmStyle,
    RawStyle? mentionsStyle,
    RawStyle? imageViewerStyle,
    RawStyle? boardStyle,
    RawStyle? reorderableListStyle,
    RawStyle? swipeActionsStyle,
  }) => HologramThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : _recolored(this.textTheme, this.colors, colors)),
    effects: effects ?? this.effects,
    motion: motion ?? this.motion,
    controlHeight: controlHeight ?? this.controlHeight,
    density: density ?? this.density,
    controlRadius: controlRadius ?? this.controlRadius,
    panelRadius: panelRadius ?? this.panelRadius,
    fullMaxRadius: fullMaxRadius ?? this.fullMaxRadius,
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
    swapStyle: swapStyle ?? this.swapStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
  );

  /// A theme between [a] and [b]. Colours, effects, text styles, sizes and
  /// component styles change gradually, and the rest in the middle.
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
      density: RawDensity.lerp(a.density, b.density, t),
      controlRadius: l(a.controlRadius, b.controlRadius),
      panelRadius: l(a.panelRadius, b.panelRadius),
      fullMaxRadius: a.fullMaxRadius != null && b.fullMaxRadius != null
          ? l(a.fullMaxRadius!, b.fullMaxRadius!)
          : near.fullMaxRadius,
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
      swapStyle: s(a.swapStyle, b.swapStyle),
      animatedRowsStyle: s(a.animatedRowsStyle, b.animatedRowsStyle),
      counterStyle: s(a.counterStyle, b.counterStyle),
      arrivingTextStyle: s(a.arrivingTextStyle, b.arrivingTextStyle),
      followEndStyle: s(a.followEndStyle, b.followEndStyle),
      workMarkStyle: s(a.workMarkStyle, b.workMarkStyle),
      codeBlockStyle: s(a.codeBlockStyle, b.codeBlockStyle),
      soundBarsStyle: s(a.soundBarsStyle, b.soundBarsStyle),
      confirmStyle: s(a.confirmStyle, b.confirmStyle),
      mentionsStyle: s(a.mentionsStyle, b.mentionsStyle),
      imageViewerStyle: s(a.imageViewerStyle, b.imageViewerStyle),
      boardStyle: s(a.boardStyle, b.boardStyle),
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
      other.density == density &&
      other.controlRadius == controlRadius &&
      other.panelRadius == panelRadius &&
      other.fullMaxRadius == fullMaxRadius &&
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
      other.swapStyle == swapStyle &&
      other.animatedRowsStyle == animatedRowsStyle &&
      other.counterStyle == counterStyle &&
      other.arrivingTextStyle == arrivingTextStyle &&
      other.followEndStyle == followEndStyle &&
      other.workMarkStyle == workMarkStyle &&
      other.codeBlockStyle == codeBlockStyle &&
      other.soundBarsStyle == soundBarsStyle &&
      other.confirmStyle == confirmStyle &&
      other.mentionsStyle == mentionsStyle &&
      other.imageViewerStyle == imageViewerStyle &&
      other.boardStyle == boardStyle &&
      other.reorderableListStyle == reorderableListStyle &&
      other.swipeActionsStyle == swipeActionsStyle;

  @override
  int get hashCode => Object.hashAll([
    colors,
    textTheme,
    effects,
    motion,
    controlHeight,
    density,
    controlRadius,
    panelRadius,
    fullMaxRadius,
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
    swapStyle,
    animatedRowsStyle,
    counterStyle,
    arrivingTextStyle,
    followEndStyle,
    workMarkStyle,
    codeBlockStyle,
    soundBarsStyle,
    confirmStyle,
    mentionsStyle,
    imageViewerStyle,
    boardStyle,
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
      ..add(
        DiagnosticsProperty<HologramDensity>(
          'density',
          density,
          defaultValue: RawDensity.standard,
        ),
      )
      ..add(DoubleProperty('controlRadius', controlRadius, defaultValue: 10))
      ..add(DoubleProperty('panelRadius', panelRadius, defaultValue: 14))
      ..add(DoubleProperty('fullMaxRadius', fullMaxRadius, defaultValue: null))
      ..add(
        DiagnosticsProperty<HologramMerges>(
          'merges',
          merges,
          defaultValue: const HologramMerges(),
        ),
      );
  }
}

/// Gives Hologram's theme to everything below it, with the text style, the
/// colour of selected text and the tap targets.
///
/// {@category Theme}
class HologramTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const HologramTheme({super.key, required this.data, required this.child});

  /// The theme.
  final HologramThemeData data;

  /// What uses the theme.
  final Widget child;

  static final HologramThemeData _fallback = HologramThemeData.dark();

  /// The theme above [context], or the one for dark mode when there is none.
  static HologramThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static HologramThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedHologramTheme>()
      ?.theme
      .data;

  /// The icon called [glyph] in the theme above [context].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    Widget under = DefaultSelectionStyle(
      cursorColor: colors.light,
      selectionColor: colors.light.withValues(
        alpha: colors.isDark ? 0.34 : 0.24,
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

/// A [HologramTheme] that changes gradually when [data] changes, with
/// [HologramMotion.travel]. With Reduce Motion it changes faster.
///
/// {@category Theme}
class AnimatedHologramTheme extends StatefulWidget {
  /// Changes to a new [data] gradually.
  const AnimatedHologramTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme.
  final HologramThemeData data;

  /// What uses the theme.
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

// [text] with the inks of [was] turned into those of [now]; a colour the app
// set stays.
HologramTextTheme _recolored(
  HologramTextTheme text,
  HologramColors was,
  HologramColors now,
) {
  TextStyle inked(TextStyle style) => switch (style.color) {
    final own when own == was.inkMuted => style.copyWith(color: now.inkMuted),
    final own when own == was.ink => style.copyWith(color: now.ink),
    _ => style,
  };
  return HologramTextTheme(
    typeface: text.typeface,
    display: inked(text.display),
    headline: inked(text.headline),
    title: inked(text.title),
    heading: inked(text.heading),
    body: inked(text.body),
    bodyStrong: inked(text.bodyStrong),
    secondary: inked(text.secondary),
    label: inked(text.label),
    labelSmall: inked(text.labelSmall),
    caption: inked(text.caption),
    figure: inked(text.figure),
  );
}
