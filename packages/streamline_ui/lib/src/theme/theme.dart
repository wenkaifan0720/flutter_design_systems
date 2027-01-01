import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import 'colors.dart';
import 'device.dart';
import 'effects.dart';
import 'fonts.dart';
import 'merge.dart';
import 'motion.dart';
import 'style.dart';

/// Streamline's text styles, in Jost, a geometric sans serif.
///
/// {@category Theme}
@immutable
class StreamlineTextTheme with Diagnosticable {
  /// Text styles with each one given.
  const StreamlineTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.label,
    required this.small,
    required this.overline,
    required this.legend,
    this.capitals = true,
  });

  /// Streamline's text styles in the text colours of [colors]. [fontFamily] sets your own typeface, from [fontPackage]
  /// when it comes with a package.
  factory StreamlineTextTheme.from(
    StreamlineColors colors, {
    String? fontFamily,
    String? fontPackage,
  }) {
    // The family and its fallbacks as Flutter registers them, and no `package:`
    // on the styles: a style keeps its package under another (TextStyle.merge),
    // which would put it before an app's own family.
    const names = TextStyle(
      fontFamily: streamlineFontFamily,
      package: streamlineFontPackage,
      fontFamilyFallback: streamlineFontFamilyFallback,
    );
    final family = fontFamily == null
        ? names.fontFamily
        : fontPackage == null
        ? fontFamily
        : 'packages/$fontPackage/$fontFamily';
    TextStyle jost(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
      double? tracking,
    }) => TextStyle(
      fontFamily: family,
      fontFamilyFallback: rawWithKeySigns(names.fontFamilyFallback),
      fontSize: size,
      fontWeight: weight,
      height: height,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: tracking,
      color: color,
    );
    return StreamlineTextTheme(
      display: jost(
        25,
        FontWeight.w600,
        colors.ink,
        height: 1.15,
        tracking: 2.4,
      ),
      title: jost(21, FontWeight.w600, colors.ink, height: 1.25, tracking: 0.6),
      heading: jost(
        17,
        FontWeight.w600,
        colors.ink,
        height: 1.3,
        tracking: 0.3,
      ),
      body: jost(15.5, FontWeight.w400, colors.ink, height: 1.35),
      label: jost(14, FontWeight.w500, colors.ink, height: 1.3),
      small: jost(13, FontWeight.w400, colors.inkSoft, height: 1.35),
      overline: jost(
        11.5,
        FontWeight.w600,
        colors.inkSoft,
        height: 1.3,
        tracking: 2.2,
      ),
      legend: jost(
        13.5,
        FontWeight.w600,
        colors.ink,
        height: 1.2,
        tracking: 1.5,
      ),
    );
  }

  /// Large numbers and page titles, in capitals.
  final TextStyle display;

  /// Titles of screens and dialogs.
  final TextStyle title;

  /// Section headings.
  final TextStyle heading;

  /// Running text.
  final TextStyle body;

  /// Field labels and the rows of lists and menus.
  final TextStyle label;

  /// Help texts, captions and other secondary text.
  final TextStyle small;

  /// Small headings over a group, in capitals.
  final TextStyle overline;

  /// The labels of buttons, in capitals.
  final TextStyle legend;

  /// Whether [legend], [overline] and [display] text is in capitals.
  ///
  /// The capitals follow the language, as [upperCaseFor] makes them: a Turkish `i` keeps its dot, and Greek loses its
  /// accents.
  final bool capitals;

  /// [text] in capitals for [locale] when [capitals] is true, else unchanged.
  String caps(String text, Locale? locale) =>
      capitals ? upperCaseFor(text, locale) : text;

  /// A copy with the given styles replaced.
  StreamlineTextTheme copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? label,
    TextStyle? small,
    TextStyle? overline,
    TextStyle? legend,
    bool? capitals,
  }) => StreamlineTextTheme(
    display: display ?? this.display,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    label: label ?? this.label,
    small: small ?? this.small,
    overline: overline ?? this.overline,
    legend: legend ?? this.legend,
    capitals: capitals ?? this.capitals,
  );

  /// These styles for other colours: a style in one of [from]'s two text colours takes [to]'s. Everything else about it
  /// stays.
  StreamlineTextTheme _recoloured(StreamlineColors from, StreamlineColors to) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.ink && !(quiet && c == from.inkSoft) =>
            style.copyWith(color: to.ink),
          final c when c == from.inkSoft => style.copyWith(color: to.inkSoft),
          _ => style,
        };
    return StreamlineTextTheme(
      display: on(display),
      title: on(title),
      heading: on(heading),
      body: on(body),
      label: on(label),
      small: on(small, quiet: true),
      overline: on(overline, quiet: true),
      legend: on(legend),
      capitals: capitals,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StreamlineTextTheme &&
      other.display == display &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.label == label &&
      other.small == small &&
      other.overline == overline &&
      other.legend == legend &&
      other.capitals == capitals;

  @override
  int get hashCode => Object.hash(
    display,
    title,
    heading,
    body,
    label,
    small,
    overline,
    legend,
    capitals,
  );
}

/// The corner radii and the width of the chrome edge. Buttons and chips have fully round ends unless [key] or
/// [fullMaxRadius] says otherwise.
///
/// {@category Theme}
@immutable
class StreamlineShapes with Diagnosticable {
  /// Shapes with the given values; the defaults are Streamline's.
  const StreamlineShapes({
    this.field = 14,
    this.card = 22,
    this.menu = 16,
    this.row = 12,
    this.dialog = 24,
    this.bezel = 3,
    this.key,
    this.fullMaxRadius,
  });

  /// The corner radius of a text field.
  final double field;

  /// The corner radius of a card.
  final double card;

  /// The corner radius of a menu.
  final double menu;

  /// The corner radius of a highlighted row in a menu or list.
  final double row;

  /// The corner radius of a dialog.
  final double dialog;

  /// The width of a card's chrome edge. The edges of all other components change in proportion, and what a card, a menu
  /// or a dialog holds moves in with a wider one. A component in a recess has no chrome edge.
  final double bezel;

  /// The corner radius of buttons, chips, the places in a navigation and the buttons in a field. Null gives fully round
  /// ends.
  final double? key;

  /// The largest corner radius of what has fully round ends: buttons, chips, tags, badges, the places in a navigation
  /// bar and the days of a calendar. Null sets no limit.
  ///
  /// Below 24 the corners of small components, as a checkbox or a segment, shrink in proportion: half as round at 12,
  /// square at 0.
  final double? fullMaxRadius;

  /// A copy with the given values replaced.
  StreamlineShapes copyWith({
    double? field,
    double? card,
    double? menu,
    double? row,
    double? dialog,
    double? bezel,
    double? key,
    double? fullMaxRadius,
  }) => StreamlineShapes(
    field: field ?? this.field,
    card: card ?? this.card,
    menu: menu ?? this.menu,
    row: row ?? this.row,
    dialog: dialog ?? this.dialog,
    bezel: bezel ?? this.bezel,
    key: key ?? this.key,
    fullMaxRadius: fullMaxRadius ?? this.fullMaxRadius,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineShapes &&
      other.field == field &&
      other.card == card &&
      other.menu == menu &&
      other.row == row &&
      other.dialog == dialog &&
      other.bezel == bezel &&
      other.key == key &&
      other.fullMaxRadius == fullMaxRadius;

  @override
  int get hashCode =>
      Object.hash(field, card, menu, row, dialog, bezel, key, fullMaxRadius);
}

/// How compact the controls are. It is ui_core's [RawDensity].
///
/// {@category Theme}
typedef StreamlineDensity = RawDensity;

/// Streamline's theme: the colours, text styles, shapes, effects and icons of its components, and a style for each kind
/// of component.
///
/// ```dart
/// StreamlineApp(
///   theme: StreamlineThemeData.light(),
///   darkTheme: StreamlineThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class StreamlineThemeData with Diagnosticable {
  /// A theme with the given values; what is null is Streamline's own in light mode.
  StreamlineThemeData({
    StreamlineColors? colors,
    StreamlineTextTheme? textTheme,
    this.shapes = const StreamlineShapes(),
    this.effects = StreamlineEffects.standard,
    RawGlyphs? glyphs,
    this.merges = const StreamlineMerges(),
    this._density,
    this.device,
    this.motion = const StreamlineMotion(),
    this.buttonStyle,
    this.primaryButtonStyle,
    this.chromeButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.toolbarStyle,
    this.fabStyle,
    this.cardStyle,
    this.dialogStyle,
    this.progressStyle,
    this.chartStyle,
    this.chatBubbleStyle,
    this.segmentedStyle,
    this.toggleGroupStyle,
    this.tabsStyle,
    this.chipStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.colorPickerStyle,
    this.datePickerStyle,
    this.timeFieldStyle,
    this.calendarStyle,
    this.kbdStyle,
    this.statStyle,
    this.avatarStyle,
    this.descriptionListStyle,
    this.pageDotsStyle,
    this.ratingStyle,
    this.carouselStyle,
    this.donutChartStyle,
    this.gaugeStyle,
    this.heatmapStyle,
    this.textFieldStyle,
    this.numberFieldStyle,
    this.otpFieldStyle,
    this.inputGroupStyle,
    this.rangeSliderStyle,
    this.tagInputStyle,
    this.fileUploadStyle,
    this.buttonGroupStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.checkboxGroupStyle,
    this.radioGroupStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.listRowStyle,
    this.dividerStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.sectionHeaderStyle,
    this.listGroupStyle,
    this.treeViewStyle,
    this.menuStyle,
    this.selectStyle,
    this.menuBarStyle,
    this.appBarStyle,
    this.scaffoldStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.navigationStyle,
    this.stepProgressStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.sheetStyle,
    this.actionSheetStyle,
    this.commandPaletteStyle,
    this.tourStyle,
    this.disclosureStyle,
    this.accordionStyle,
    this.splitViewStyle,
    this.scrollAreaStyle,
    this.mediaStyle,
    this.dialPickerStyle,
    this.rulerPickerStyle,
    this.wheelPickerStyle,
    this.readoutStyle,
    this.sliderStyle,
    this.badgeStyle,
    this.statusViewStyle,
    this.spinnerStyle,
    this.refreshStyle,
    this.tagStyle,
    this.bannerStyle,
    this.meterStyle,
    this.skeletonStyle,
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
    this.toastStyle,
  }) : colors = colors ?? const StreamlineColors.light(),
       textTheme =
           textTheme ??
           StreamlineTextTheme.from(colors ?? const StreamlineColors.light()),
       glyphs = glyphs ?? streamlineGlyphs;

  /// The theme in light mode: cream enamel and silver chrome.
  factory StreamlineThemeData.light({
    StreamlineEffects effects = StreamlineEffects.standard,
  }) => StreamlineThemeData(
    colors: const StreamlineColors.light(),
    effects: effects,
  );

  /// The theme in dark mode: navy enamel, darker chrome and warm lamps.
  factory StreamlineThemeData.dark({
    StreamlineEffects effects = StreamlineEffects.standard,
  }) => StreamlineThemeData(
    colors: const StreamlineColors.dark(),
    effects: effects,
  );

  /// The old name of [StreamlineThemeData.light].
  @Deprecated(
    'Use StreamlineThemeData.light. This was deprecated after streamline_ui 5.1.2.',
  )
  factory StreamlineThemeData.day({StreamlineEffects effects}) =
      StreamlineThemeData.light;

  /// The old name of [StreamlineThemeData.dark].
  @Deprecated(
    'Use StreamlineThemeData.dark. This was deprecated after streamline_ui 5.1.2.',
  )
  factory StreamlineThemeData.night({StreamlineEffects effects}) =
      StreamlineThemeData.dark;

  /// A theme from a few colours, as [StreamlineColors.from] makes them.
  factory StreamlineThemeData.from({
    required Brightness brightness,
    Color? accent,
    Color? enamel,
    Color? page,
    Color? ink,
    StreamlineEffects effects = StreamlineEffects.standard,
  }) => StreamlineThemeData(
    colors: StreamlineColors.from(
      brightness: brightness,
      accent: accent,
      enamel: enamel,
      page: page,
      ink: ink,
    ),
    effects: effects,
  );

  /// The colours.
  final StreamlineColors colors;

  /// The text styles.
  final StreamlineTextTheme textTheme;

  /// The corner radii and the width of the chrome edge.
  final StreamlineShapes shapes;

  /// How strongly the chrome, plastic and enamel shine.
  final StreamlineEffects effects;

  /// The icons ui_core's components use.
  final RawGlyphs glyphs;

  /// How each kind of component stands on a card, a dialog or a bar ([StreamlineMerge]): in a recess unless given. A
  /// [StreamlineMergeScope] wins over it.
  ///
  /// ```dart
  /// StreamlineThemeData.light().copyWith(
  ///   merges: const StreamlineMerges(
  ///     byKind: {StreamlineButton: StreamlineMerge.separate},
  ///   ),
  /// )
  /// ```
  final StreamlineMerges merges;

  /// How compact the controls are: each step takes 4 from the height and 2 from the padding at either end. A
  /// `minimumSize` or `padding` in a style is used as given, and tap targets stay as large.
  StreamlineDensity get density =>
      _density ?? device?.density ?? StreamlineDensity.standard;
  final StreamlineDensity? _density;

  /// The device that the components are made for: [StreamlineDevice.desktop] or
  /// [StreamlineDevice.mobile]. When null, they have the sizes of [StreamlineDevice.mobile] everywhere.
  final StreamlineDevice? device;

  /// How fast buttons go down and come back.
  final StreamlineMotion motion;

  /// Every [StreamlineButton]'s style, under its own.
  final StreamlineStyle? buttonStyle;

  /// Every [StreamlineButton.primary]'s style, under its own.
  final StreamlineStyle? primaryButtonStyle;

  /// Every [StreamlineButton.chrome]'s style, under its own.
  final StreamlineStyle? chromeButtonStyle;

  /// Every [StreamlineButton.text]'s style, under its own.
  final StreamlineStyle? textButtonStyle;

  /// Every [StreamlineIconButton]'s style, under its own.
  final StreamlineStyle? iconButtonStyle;

  /// The style of every [StreamlineToolbar], under its own.
  final StreamlineStyle? toolbarStyle;

  /// The style of every [StreamlineFloatingActionButton], under its own.
  final StreamlineStyle? fabStyle;

  /// The style of every [StreamlineCard], under its own.
  final StreamlineStyle? cardStyle;

  /// The style of every [StreamlineDialog], under its own.
  final StreamlineStyle? dialogStyle;

  /// The style of every [StreamlineProgressBar], under its own.
  final StreamlineStyle? progressStyle;

  /// The style of every [StreamlineLineChart], [StreamlineAreaChart], [StreamlineBarChart], [StreamlineScatterChart]
  /// and [StreamlineSparkline], under its own.
  final StreamlineStyle? chartStyle;

  /// The style of every [StreamlineChatBubble], under its own.
  final StreamlineStyle? chatBubbleStyle;

  /// The style of every [StreamlineSegmentedButton], under its own.
  final StreamlineStyle? segmentedStyle;

  /// The style of every [StreamlineToggleGroup], under its own.
  final StreamlineStyle? toggleGroupStyle;

  /// The style of every [StreamlineTabBar], under its own.
  final StreamlineStyle? tabsStyle;

  /// The style of every [StreamlineChip], under its own.
  final StreamlineStyle? chipStyle;

  /// The style of every [StreamlineTable], under its own.
  final StreamlineStyle? tableStyle;

  /// The style of every [StreamlineDataTable], under its own.
  final StreamlineStyle? dataTableStyle;

  /// The style of every [StreamlineColorPicker], under its own.
  final StreamlineStyle? colorPickerStyle;

  /// The style of every [StreamlineDatePicker], [StreamlineDateRangePicker] and [StreamlineDateTimePicker], under its
  /// own.
  final StreamlineStyle? datePickerStyle;

  /// The style of every [StreamlineTimePicker], [StreamlineTimeField] and [StreamlineDateField], under its own.
  final StreamlineStyle? timeFieldStyle;

  /// The style of every [StreamlineCalendar], under its own.
  final StreamlineStyle? calendarStyle;

  /// The style of every [StreamlineKbd], under its own.
  final StreamlineStyle? kbdStyle;

  /// The style of every [StreamlineStat], under its own.
  final StreamlineStyle? statStyle;

  /// The style of every [StreamlineAvatar], under its own.
  final StreamlineStyle? avatarStyle;

  /// The style of every [StreamlineDescriptionList], under its own.
  final StreamlineStyle? descriptionListStyle;

  /// The style of every [StreamlinePageDots], under its own.
  final StreamlineStyle? pageDotsStyle;

  /// The style of every [StreamlineRating], under its own.
  final StreamlineStyle? ratingStyle;

  /// The style of every [StreamlineCarousel], under its own.
  final StreamlineStyle? carouselStyle;

  /// The style of every [StreamlineDonutChart], under its own.
  final StreamlineStyle? donutChartStyle;

  /// The style of every [StreamlineGauge], under its own.
  final StreamlineStyle? gaugeStyle;

  /// The style of every [StreamlineHeatmap], under its own.
  final StreamlineStyle? heatmapStyle;

  /// The style of every [StreamlineTextField], [StreamlineSearchField], [StreamlinePasswordField] and
  /// [StreamlineCombobox], under its own.
  final StreamlineStyle? textFieldStyle;

  /// The style of every [StreamlineNumberField], under its own.
  final StreamlineStyle? numberFieldStyle;

  /// The style of every [StreamlineOtpField], under its own.
  final StreamlineStyle? otpFieldStyle;

  /// The style of every [StreamlineInputGroup], under its own.
  final StreamlineStyle? inputGroupStyle;

  /// The style of every [StreamlineRangeSlider], under its own.
  final StreamlineStyle? rangeSliderStyle;

  /// The style of every [StreamlineTagInput], under its own.
  final StreamlineStyle? tagInputStyle;

  /// The style of every [StreamlineFileUpload], under its own.
  final StreamlineStyle? fileUploadStyle;

  /// The style of every [StreamlineButtonGroup], under its own.
  final StreamlineStyle? buttonGroupStyle;

  /// The style of every [StreamlineSplitButton], under its own.
  final StreamlineStyle? splitButtonStyle;

  /// The style of every [StreamlineLink], under its own.
  final StreamlineStyle? linkStyle;

  /// The style of every [StreamlineCheckboxGroup], under its own.
  final StreamlineStyle? checkboxGroupStyle;

  /// The style of every [StreamlineRadioGroup], under its own.
  final StreamlineStyle? radioGroupStyle;

  /// The style of every [StreamlineCheckbox], under its own.
  final StreamlineStyle? checkboxStyle;

  /// The style of every [StreamlineRadio], under its own.
  final StreamlineStyle? radioStyle;

  /// The style of every [StreamlineSwitch], under its own.
  final StreamlineStyle? switchStyle;

  /// The style of every [StreamlineListTile], under its own.
  final StreamlineStyle? listRowStyle;

  /// The style of every [StreamlineDivider], under its own.
  final StreamlineStyle? dividerStyle;

  /// The style of every [StreamlineReorderableList], under its own.
  final StreamlineStyle? reorderableListStyle;

  /// The style of every [StreamlineSwipeActions], under its own.
  final StreamlineStyle? swipeActionsStyle;

  /// The style of every [StreamlineSectionHeader], under its own.
  final StreamlineStyle? sectionHeaderStyle;

  /// The style of every [StreamlineListGroup], under its own.
  final StreamlineStyle? listGroupStyle;

  /// The style of every [StreamlineTree], under its own.
  final StreamlineStyle? treeViewStyle;

  /// The style of every [StreamlineMenuSurface], [StreamlineMenu] and [StreamlineContextMenu], under its own.
  final StreamlineStyle? menuStyle;

  /// The style of every [StreamlineSelect] and [StreamlineMultiSelect], under its own.
  final StreamlineStyle? selectStyle;

  /// The style of every [StreamlineMenuBar], under its own.
  final StreamlineStyle? menuBarStyle;

  /// The style of every [StreamlineAppBar], under its own.
  final StreamlineStyle? appBarStyle;

  /// The style of every [StreamlineScaffold], under its own.
  final StreamlineStyle? scaffoldStyle;

  /// The style of every [StreamlineBreadcrumb], under its own.
  final StreamlineStyle? breadcrumbStyle;

  /// The style of every [StreamlinePagination], under its own.
  final StreamlineStyle? paginationStyle;

  /// The style of every [StreamlineNavigationBar] and [StreamlineNavigationRail], under its own.
  final StreamlineStyle? navigationStyle;

  /// The style of every [StreamlineStepProgress], under its own.
  final StreamlineStyle? stepProgressStyle;

  /// The style of every [StreamlineTooltip], under its own.
  final StreamlineStyle? tooltipStyle;

  /// The style of every [StreamlinePopover] and [StreamlineHoverCard], under its own.
  final StreamlineStyle? popoverStyle;

  /// The style of every [StreamlineSheet] and [StreamlineSideSheet], under its own.
  final StreamlineStyle? sheetStyle;

  /// The style of every [StreamlineActionSheet], under its own.
  final StreamlineStyle? actionSheetStyle;

  /// The style of every [StreamlineCommandPalette], under its own.
  final StreamlineStyle? commandPaletteStyle;

  /// The style of every [StreamlineTour], under its own.
  final StreamlineStyle? tourStyle;

  /// The style of every [StreamlineDisclosure], under its own.
  final StreamlineStyle? disclosureStyle;

  /// The style of every [StreamlineAccordion], under its own.
  final StreamlineStyle? accordionStyle;

  /// The style of every [StreamlineSplitView], under its own.
  final StreamlineStyle? splitViewStyle;

  /// The style of every [StreamlineScrollArea], under its own.
  final StreamlineStyle? scrollAreaStyle;

  /// The style of every [StreamlineMedia], under its own.
  final StreamlineStyle? mediaStyle;

  /// The style of every [StreamlineDialPicker], under its own.
  final StreamlineStyle? dialPickerStyle;

  /// The style of every [StreamlineRulerPicker], under its own.
  final StreamlineStyle? rulerPickerStyle;

  /// The style of every [StreamlineWheelPicker], under its own.
  final StreamlineStyle? wheelPickerStyle;

  /// The style of every [StreamlineReadout], under its own.
  final StreamlineStyle? readoutStyle;

  /// The style of every [StreamlineSlider], under its own.
  final StreamlineStyle? sliderStyle;

  /// The style of every [StreamlineBadge], under its own.
  final StreamlineStyle? badgeStyle;

  /// The style of every [StreamlineStatusView], under its own.
  final StreamlineStyle? statusViewStyle;

  /// The style of every [StreamlineSpinner], under its own.
  final StreamlineStyle? spinnerStyle;

  /// The style of every [StreamlineRefreshIndicator], under its own.
  final StreamlineStyle? refreshStyle;

  /// The style of every [StreamlineTag], under its own.
  final StreamlineStyle? tagStyle;

  /// The style of every [StreamlineBanner], under its own.
  final StreamlineStyle? bannerStyle;

  /// The style of every [StreamlineMeter], under its own.
  final StreamlineStyle? meterStyle;

  /// The style of every [StreamlineSkeleton], under its own.
  final StreamlineStyle? skeletonStyle;

  /// The style of every [StreamlineTimeline], under its own.
  final StreamlineStyle? timelineStyle;

  /// The style of every [StreamlineSwap], under its own.
  final StreamlineStyle? swapStyle;

  /// The style of every [StreamlineAnimatedRows], under its own.
  final StreamlineStyle? animatedRowsStyle;

  /// The style of every [StreamlineCounter], under its own.
  final StreamlineStyle? counterStyle;

  /// The style of every [StreamlineArrivingText], under its own.
  final StreamlineStyle? arrivingTextStyle;

  /// The style of every [StreamlineFollowEnd], under its own.
  final StreamlineStyle? followEndStyle;

  /// The style of every [StreamlineWorkMark], under its own.
  final StreamlineStyle? workMarkStyle;

  /// The style of every [StreamlineCodeBlock], under its own.
  final StreamlineStyle? codeBlockStyle;

  /// The style of every [StreamlineSoundBars], under its own.
  final StreamlineStyle? soundBarsStyle;

  /// The style of every [StreamlineSlideToConfirm] and
  /// [StreamlineHoldToConfirm], under its own.
  final StreamlineStyle? confirmStyle;

  /// The style of the list in every [StreamlineMentions], under its own and over [menuStyle].
  final StreamlineStyle? mentionsStyle;

  /// The style of the buttons in [showStreamlineImageViewer].
  final StreamlineStyle? imageViewerStyle;

  /// The style of the cards in every [StreamlineBoard], under its own.
  final StreamlineStyle? boardStyle;

  /// The style of every [StreamlineToaster], under its own.
  final StreamlineStyle? toastStyle;

  /// Whether the theme is light or dark.
  Brightness get brightness => colors.brightness;

  /// A copy with the given values replaced. New [colors] without a [textTheme] recolour the text styles and keep the
  /// rest of them.
  StreamlineThemeData copyWith({
    StreamlineColors? colors,
    StreamlineTextTheme? textTheme,
    StreamlineShapes? shapes,
    StreamlineEffects? effects,
    RawGlyphs? glyphs,
    StreamlineMerges? merges,
    StreamlineDensity? density,
    StreamlineDevice? device,
    StreamlineMotion? motion,
    StreamlineStyle? buttonStyle,
    StreamlineStyle? primaryButtonStyle,
    StreamlineStyle? chromeButtonStyle,
    StreamlineStyle? textButtonStyle,
    StreamlineStyle? iconButtonStyle,
    StreamlineStyle? toolbarStyle,
    StreamlineStyle? fabStyle,
    StreamlineStyle? cardStyle,
    StreamlineStyle? dialogStyle,
    StreamlineStyle? progressStyle,
    StreamlineStyle? chartStyle,
    StreamlineStyle? chatBubbleStyle,
    StreamlineStyle? segmentedStyle,
    StreamlineStyle? toggleGroupStyle,
    StreamlineStyle? tabsStyle,
    StreamlineStyle? chipStyle,
    StreamlineStyle? tableStyle,
    StreamlineStyle? dataTableStyle,
    StreamlineStyle? colorPickerStyle,
    StreamlineStyle? datePickerStyle,
    StreamlineStyle? timeFieldStyle,
    StreamlineStyle? calendarStyle,
    StreamlineStyle? kbdStyle,
    StreamlineStyle? statStyle,
    StreamlineStyle? avatarStyle,
    StreamlineStyle? descriptionListStyle,
    StreamlineStyle? pageDotsStyle,
    StreamlineStyle? ratingStyle,
    StreamlineStyle? carouselStyle,
    StreamlineStyle? donutChartStyle,
    StreamlineStyle? gaugeStyle,
    StreamlineStyle? heatmapStyle,
    StreamlineStyle? textFieldStyle,
    StreamlineStyle? numberFieldStyle,
    StreamlineStyle? otpFieldStyle,
    StreamlineStyle? inputGroupStyle,
    StreamlineStyle? rangeSliderStyle,
    StreamlineStyle? tagInputStyle,
    StreamlineStyle? fileUploadStyle,
    StreamlineStyle? buttonGroupStyle,
    StreamlineStyle? splitButtonStyle,
    StreamlineStyle? linkStyle,
    StreamlineStyle? checkboxGroupStyle,
    StreamlineStyle? radioGroupStyle,
    StreamlineStyle? checkboxStyle,
    StreamlineStyle? radioStyle,
    StreamlineStyle? switchStyle,
    StreamlineStyle? listRowStyle,
    StreamlineStyle? dividerStyle,
    StreamlineStyle? reorderableListStyle,
    StreamlineStyle? swipeActionsStyle,
    StreamlineStyle? sectionHeaderStyle,
    StreamlineStyle? listGroupStyle,
    StreamlineStyle? treeViewStyle,
    StreamlineStyle? menuStyle,
    StreamlineStyle? selectStyle,
    StreamlineStyle? menuBarStyle,
    StreamlineStyle? appBarStyle,
    StreamlineStyle? scaffoldStyle,
    StreamlineStyle? breadcrumbStyle,
    StreamlineStyle? paginationStyle,
    StreamlineStyle? navigationStyle,
    StreamlineStyle? stepProgressStyle,
    StreamlineStyle? tooltipStyle,
    StreamlineStyle? popoverStyle,
    StreamlineStyle? sheetStyle,
    StreamlineStyle? actionSheetStyle,
    StreamlineStyle? commandPaletteStyle,
    StreamlineStyle? tourStyle,
    StreamlineStyle? disclosureStyle,
    StreamlineStyle? accordionStyle,
    StreamlineStyle? splitViewStyle,
    StreamlineStyle? scrollAreaStyle,
    StreamlineStyle? mediaStyle,
    StreamlineStyle? dialPickerStyle,
    StreamlineStyle? rulerPickerStyle,
    StreamlineStyle? wheelPickerStyle,
    StreamlineStyle? readoutStyle,
    StreamlineStyle? sliderStyle,
    StreamlineStyle? badgeStyle,
    StreamlineStyle? statusViewStyle,
    StreamlineStyle? spinnerStyle,
    StreamlineStyle? refreshStyle,
    StreamlineStyle? tagStyle,
    StreamlineStyle? bannerStyle,
    StreamlineStyle? meterStyle,
    StreamlineStyle? skeletonStyle,
    StreamlineStyle? timelineStyle,
    StreamlineStyle? swapStyle,
    StreamlineStyle? animatedRowsStyle,
    StreamlineStyle? counterStyle,
    StreamlineStyle? arrivingTextStyle,
    StreamlineStyle? followEndStyle,
    StreamlineStyle? workMarkStyle,
    StreamlineStyle? codeBlockStyle,
    StreamlineStyle? soundBarsStyle,
    StreamlineStyle? confirmStyle,
    StreamlineStyle? mentionsStyle,
    StreamlineStyle? imageViewerStyle,
    StreamlineStyle? boardStyle,
    StreamlineStyle? toastStyle,
  }) => StreamlineThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors != null && colors != this.colors
            ? this.textTheme._recoloured(this.colors, colors)
            : this.textTheme),
    shapes: shapes ?? this.shapes,
    effects: effects ?? this.effects,
    glyphs: glyphs ?? this.glyphs,
    merges: merges ?? this.merges,
    density: density ?? _density,
    device: device ?? this.device,
    motion: motion ?? this.motion,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    chromeButtonStyle: chromeButtonStyle ?? this.chromeButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    fabStyle: fabStyle ?? this.fabStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    tabsStyle: tabsStyle ?? this.tabsStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    statStyle: statStyle ?? this.statStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    donutChartStyle: donutChartStyle ?? this.donutChartStyle,
    gaugeStyle: gaugeStyle ?? this.gaugeStyle,
    heatmapStyle: heatmapStyle ?? this.heatmapStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    inputGroupStyle: inputGroupStyle ?? this.inputGroupStyle,
    rangeSliderStyle: rangeSliderStyle ?? this.rangeSliderStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    checkboxGroupStyle: checkboxGroupStyle ?? this.checkboxGroupStyle,
    radioGroupStyle: radioGroupStyle ?? this.radioGroupStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    listRowStyle: listRowStyle ?? this.listRowStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    listGroupStyle: listGroupStyle ?? this.listGroupStyle,
    treeViewStyle: treeViewStyle ?? this.treeViewStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    tourStyle: tourStyle ?? this.tourStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    accordionStyle: accordionStyle ?? this.accordionStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    dialPickerStyle: dialPickerStyle ?? this.dialPickerStyle,
    rulerPickerStyle: rulerPickerStyle ?? this.rulerPickerStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    readoutStyle: readoutStyle ?? this.readoutStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    refreshStyle: refreshStyle ?? this.refreshStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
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
    toastStyle: toastStyle ?? this.toastStyle,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.shapes == shapes &&
      other.effects == effects &&
      other.glyphs == glyphs &&
      other.merges == merges &&
      other._density == _density &&
      other.device == device &&
      other.motion == motion &&
      other.buttonStyle == buttonStyle &&
      other.primaryButtonStyle == primaryButtonStyle &&
      other.chromeButtonStyle == chromeButtonStyle &&
      other.textButtonStyle == textButtonStyle &&
      other.iconButtonStyle == iconButtonStyle &&
      other.toolbarStyle == toolbarStyle &&
      other.fabStyle == fabStyle &&
      other.cardStyle == cardStyle &&
      other.dialogStyle == dialogStyle &&
      other.progressStyle == progressStyle &&
      other.chartStyle == chartStyle &&
      other.chatBubbleStyle == chatBubbleStyle &&
      other.segmentedStyle == segmentedStyle &&
      other.toggleGroupStyle == toggleGroupStyle &&
      other.tabsStyle == tabsStyle &&
      other.chipStyle == chipStyle &&
      other.tableStyle == tableStyle &&
      other.dataTableStyle == dataTableStyle &&
      other.colorPickerStyle == colorPickerStyle &&
      other.datePickerStyle == datePickerStyle &&
      other.timeFieldStyle == timeFieldStyle &&
      other.calendarStyle == calendarStyle &&
      other.kbdStyle == kbdStyle &&
      other.statStyle == statStyle &&
      other.avatarStyle == avatarStyle &&
      other.descriptionListStyle == descriptionListStyle &&
      other.pageDotsStyle == pageDotsStyle &&
      other.ratingStyle == ratingStyle &&
      other.carouselStyle == carouselStyle &&
      other.donutChartStyle == donutChartStyle &&
      other.gaugeStyle == gaugeStyle &&
      other.heatmapStyle == heatmapStyle &&
      other.textFieldStyle == textFieldStyle &&
      other.numberFieldStyle == numberFieldStyle &&
      other.otpFieldStyle == otpFieldStyle &&
      other.inputGroupStyle == inputGroupStyle &&
      other.rangeSliderStyle == rangeSliderStyle &&
      other.tagInputStyle == tagInputStyle &&
      other.fileUploadStyle == fileUploadStyle &&
      other.buttonGroupStyle == buttonGroupStyle &&
      other.splitButtonStyle == splitButtonStyle &&
      other.linkStyle == linkStyle &&
      other.checkboxGroupStyle == checkboxGroupStyle &&
      other.radioGroupStyle == radioGroupStyle &&
      other.checkboxStyle == checkboxStyle &&
      other.radioStyle == radioStyle &&
      other.switchStyle == switchStyle &&
      other.listRowStyle == listRowStyle &&
      other.dividerStyle == dividerStyle &&
      other.reorderableListStyle == reorderableListStyle &&
      other.swipeActionsStyle == swipeActionsStyle &&
      other.sectionHeaderStyle == sectionHeaderStyle &&
      other.listGroupStyle == listGroupStyle &&
      other.treeViewStyle == treeViewStyle &&
      other.menuStyle == menuStyle &&
      other.selectStyle == selectStyle &&
      other.menuBarStyle == menuBarStyle &&
      other.appBarStyle == appBarStyle &&
      other.scaffoldStyle == scaffoldStyle &&
      other.breadcrumbStyle == breadcrumbStyle &&
      other.paginationStyle == paginationStyle &&
      other.navigationStyle == navigationStyle &&
      other.stepProgressStyle == stepProgressStyle &&
      other.tooltipStyle == tooltipStyle &&
      other.popoverStyle == popoverStyle &&
      other.sheetStyle == sheetStyle &&
      other.actionSheetStyle == actionSheetStyle &&
      other.commandPaletteStyle == commandPaletteStyle &&
      other.tourStyle == tourStyle &&
      other.disclosureStyle == disclosureStyle &&
      other.accordionStyle == accordionStyle &&
      other.splitViewStyle == splitViewStyle &&
      other.scrollAreaStyle == scrollAreaStyle &&
      other.mediaStyle == mediaStyle &&
      other.dialPickerStyle == dialPickerStyle &&
      other.rulerPickerStyle == rulerPickerStyle &&
      other.wheelPickerStyle == wheelPickerStyle &&
      other.readoutStyle == readoutStyle &&
      other.sliderStyle == sliderStyle &&
      other.badgeStyle == badgeStyle &&
      other.statusViewStyle == statusViewStyle &&
      other.spinnerStyle == spinnerStyle &&
      other.refreshStyle == refreshStyle &&
      other.tagStyle == tagStyle &&
      other.bannerStyle == bannerStyle &&
      other.meterStyle == meterStyle &&
      other.skeletonStyle == skeletonStyle &&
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
      other.toastStyle == toastStyle;

  @override
  int get hashCode => Object.hashAll([
    colors,
    textTheme,
    shapes,
    effects,
    glyphs,
    merges,
    _density,
    device,
    motion,
    buttonStyle,
    primaryButtonStyle,
    chromeButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    toolbarStyle,
    fabStyle,
    cardStyle,
    dialogStyle,
    progressStyle,
    chartStyle,
    chatBubbleStyle,
    segmentedStyle,
    toggleGroupStyle,
    tabsStyle,
    chipStyle,
    tableStyle,
    dataTableStyle,
    colorPickerStyle,
    datePickerStyle,
    timeFieldStyle,
    calendarStyle,
    kbdStyle,
    statStyle,
    avatarStyle,
    descriptionListStyle,
    pageDotsStyle,
    ratingStyle,
    carouselStyle,
    donutChartStyle,
    gaugeStyle,
    heatmapStyle,
    textFieldStyle,
    numberFieldStyle,
    otpFieldStyle,
    inputGroupStyle,
    rangeSliderStyle,
    tagInputStyle,
    fileUploadStyle,
    buttonGroupStyle,
    splitButtonStyle,
    linkStyle,
    checkboxGroupStyle,
    radioGroupStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    listRowStyle,
    dividerStyle,
    reorderableListStyle,
    swipeActionsStyle,
    sectionHeaderStyle,
    listGroupStyle,
    treeViewStyle,
    menuStyle,
    selectStyle,
    menuBarStyle,
    appBarStyle,
    scaffoldStyle,
    breadcrumbStyle,
    paginationStyle,
    navigationStyle,
    stepProgressStyle,
    tooltipStyle,
    popoverStyle,
    sheetStyle,
    actionSheetStyle,
    commandPaletteStyle,
    tourStyle,
    disclosureStyle,
    accordionStyle,
    splitViewStyle,
    scrollAreaStyle,
    mediaStyle,
    dialPickerStyle,
    rulerPickerStyle,
    wheelPickerStyle,
    readoutStyle,
    sliderStyle,
    badgeStyle,
    statusViewStyle,
    spinnerStyle,
    refreshStyle,
    tagStyle,
    bannerStyle,
    meterStyle,
    skeletonStyle,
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
    toastStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<StreamlineColors>('colors', colors))
      ..add(DiagnosticsProperty<StreamlineEffects>('effects', effects))
      ..add(
        DiagnosticsProperty<StreamlineMerges>(
          'merges',
          merges,
          defaultValue: const StreamlineMerges(),
        ),
      )
      ..add(
        EnumProperty<StreamlineDevice>('device', device, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<StreamlineDensity>(
          'density',
          density,
          defaultValue: StreamlineDensity.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<StreamlineMotion>(
          'motion',
          motion,
          defaultValue: const StreamlineMotion(),
        ),
      );
  }
}

/// Shows [child] with [data], the theme a component makes from the one round it. Not exported.
Widget streamlinePartTheme({
  required StreamlineThemeData data,
  required Widget child,
}) => StreamlineTheme._ofPart(data: data, child: child);

/// The context from which a route opened at [context] takes its themes: outside the component that [context] is in, so
/// that the theme a component made for its own content stays in it. Not exported.
BuildContext streamlineThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! StreamlineTheme) return true;
    if (scope._ofPart) from = element;
    return scope._ofPart;
  });
  return from;
}

/// Gives the components below it a [StreamlineThemeData].
///
/// {@category Theme}
class StreamlineTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  /// Gives [data] to [child].
  const StreamlineTheme({super.key, required this.data, required super.child})
    : _ofPart = false;

  const StreamlineTheme._ofPart({required this.data, required super.child})
    : _ofPart = true;

  /// The theme.
  final StreamlineThemeData data;

  // Whether a part put it round what is in it.
  final bool _ofPart;

  /// Streamline's least tap targets: 36 by 36 for a finger, 24 by 24 for a mouse. A component drawn smaller, as a
  /// checkbox, takes taps in that much space round it.
  ///
  /// [StreamlineHost], which is in [StreamlineApp], sets them unless there is a `RawTapTargetScope` above it. For the
  /// larger targets of a platform put one round the app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: StreamlineApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size.square(36));

  static final StreamlineThemeData _fallback = StreamlineThemeData();

  /// The nearest theme, or Streamline's light theme when there is none.
  static StreamlineThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StreamlineTheme>()?.data ??
      _fallback;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      StreamlineTheme(data: data, child: child);

  @override
  bool updateShouldNotify(StreamlineTheme oldWidget) => data != oldWidget.data;
}
