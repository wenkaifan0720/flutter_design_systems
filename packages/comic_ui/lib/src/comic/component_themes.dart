import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How one part looks, as Material's `ButtonStyle` is: every property resolves for the part's states
/// ([WidgetState.disabled], [WidgetState.hovered], [WidgetState.focused], [WidgetState.pressed],
/// [WidgetState.selected], [WidgetState.error]).
///
/// A part reads each property from its own `style:` first, then from its component theme on `ComicThemeData`, then
/// from the theme-wide knobs (`shapes`, `strokes`, `density`, `typeface`), then from the look's own default. A property
/// that is null, or resolves to null for the states at hand, falls through to the next.
///
/// | property | what it sets |
/// |---|---|
/// | [fill] | the part or plate |
/// | [foreground] | the text and icons on it |
/// | [edge] | the border's colour, at the look's width |
/// | [overlay] | the tint over the part in the states it names, drawn as given; with none the look tints the part evenly in its letters' ink, lighter under the pointer than under a press |
/// | [side] | the whole border, colour and width; it wins over [edge] |
/// | [shape] | the outline: Comic's panel, balloon or burst borders, or any [OutlinedBorder] |
/// | [padding] | the space between the border and what stands inside |
/// | [minimumSize] | the least the part stands; the tap target stays the smallest target in force ([comicTargetOf]) |
/// | [textStyle] | the text's style, merged over the look's (its colour comes from [foreground]) |
/// | [iconSize] | an icon's size |
///
/// Each part's doc says which properties it reads. Its shape animates when a state changes it, as a Material 3 button's
/// does.
///
/// ```dart
/// ComicChip(
///   Text('Jazz'),
///   onPressed: () {},
///   style: ComicStyle(
///     shape: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.pressed)
///           ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)))
///           : const RoundedRectangleBorder(),
///     ),
///     padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
///   ),
/// )
/// ```
///
/// An alias for [RawStyle].
typedef ComicStyle = RawStyle;

/// Every part theme in one, as `ThemeData` holds Material's: what `ComicThemeData.components` carries and lerps. Each
/// property is a [ComicStyle] that the parts it names read below their own `style:` and above the theme-wide knobs; every
/// property left empty draws the look's own.
///
/// ```dart
/// final theme = ComicThemeData(
///   components: const ComicComponentThemes(
///     filledButtonStyle: ComicStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 28))),
///     cardStyle: ComicStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(24))),
///   ),
/// );
/// ```
@immutable
class ComicComponentThemes with Diagnosticable {
  /// All empty: the look's own throughout.
  const ComicComponentThemes({
    this.filledButtonStyle = const ComicStyle(),
    this.buttonStyle = const ComicStyle(),
    this.textButtonStyle = const ComicStyle(),
    this.iconButtonStyle = const ComicStyle(),
    this.checkboxStyle = const ComicStyle(),
    this.radioStyle = const ComicStyle(),
    this.switchStyle = const ComicStyle(),
    this.textFieldStyle = const ComicStyle(),
    this.chipStyle = const ComicStyle(),
    this.sliderStyle = const ComicStyle(),
    this.segmentedButtonStyle = const ComicStyle(),
    this.cardStyle = const ComicStyle(),
    this.dialogStyle = const ComicStyle(),
    this.sheetStyle = const ComicStyle(),
    this.menuStyle = const ComicStyle(),
    this.snackBarStyle = const ComicStyle(),
    this.tooltipStyle = const ComicStyle(),
    this.badgeStyle = const ComicStyle(),
    this.avatarStyle = const ComicStyle(),
    this.optionStyle = const ComicStyle(),
    this.stepperStyle = const ComicStyle(),
    this.datePickerStyle = const ComicStyle(),
    this.timePickerStyle = const ComicStyle(),
    this.listTileStyle = const ComicStyle(),
    this.listSectionStyle = const ComicStyle(),
    this.tableStyle = const ComicStyle(),
    this.treeStyle = const ComicStyle(),
    this.appBarStyle = const ComicStyle(),
    this.navigationBarStyle = const ComicStyle(),
    this.navigationRailStyle = const ComicStyle(),
    this.navigationDrawerStyle = const ComicStyle(),
    this.tabBarStyle = const ComicStyle(),
    this.breadcrumbStyle = const ComicStyle(),
    this.paginationStyle = const ComicStyle(),
    this.stepProgressStyle = const ComicStyle(),
    this.bannerStyle = const ComicStyle(),
    this.toastStyle = const ComicStyle(),
    this.popoverStyle = const ComicStyle(),
    this.progressStyle = const ComicStyle(),
    this.meterStyle = const ComicStyle(),
    this.disclosureStyle = const ComicStyle(),
    this.sectionHeaderStyle = const ComicStyle(),
    this.tagStyle = const ComicStyle(),
    this.dividerStyle = const ComicStyle(),
    this.timelineStyle = const ComicStyle(),
    this.chartStyle = const ComicStyle(),
    this.panelStyle = const ComicStyle(),
    this.captionStyle = const ComicStyle(),
    this.balloonStyle = const ComicStyle(),
    this.burstStyle = const ComicStyle(),
    this.emptyStateStyle = const ComicStyle(),
    this.scaffoldStyle = const ComicStyle(),
    this.scrollAreaStyle = const ComicStyle(),
    this.splitButtonStyle = const ComicStyle(),
    this.fileUploadStyle = const ComicStyle(),
    this.ratingStyle = const ComicStyle(),
  });

  /// A filled button's (`ComicButton.filled`).
  final ComicStyle filledButtonStyle;

  /// An outlined button's (`ComicButton`).
  final ComicStyle buttonStyle;

  /// A text button's (`ComicButton.text`) and a link's.
  final ComicStyle textButtonStyle;

  /// An icon button's (`ComicIconButton`, `ComicSendButton`).
  final ComicStyle iconButtonStyle;

  /// A tick box's (`ComicCheckbox`, `ComicCheckRow`).
  final ComicStyle checkboxStyle;

  /// A radio's (`ComicRadioGroup`, `ComicChoices`).
  final ComicStyle radioStyle;

  /// A switch's (`ComicSwitch`, `ComicSwitchRow`).
  final ComicStyle switchStyle;

  /// A field's: `ComicTextField`, `ComicTextArea`, `ComicSearchField`, `ComicSelectField`, `ComicNumberField`, `ComicPasswordField`, `ComicInputGroup`, `ComicCombobox`, `ComicMultiSelect`, `ComicInputOtp` and `ComicDateField`.
  final ComicStyle textFieldStyle;

  /// A chip's (`ComicChip`, `ComicGroupChip`).
  final ComicStyle chipStyle;

  /// A slider's (`ComicSlider`, `ComicRangeSlider`).
  final ComicStyle sliderStyle;

  /// A segmented strip's (`ComicSegmentedButton`, `ComicToggleGroup`, `ComicButtonGroup`).
  final ComicStyle segmentedButtonStyle;

  /// A card's (`ComicCard`, `ComicWell`, `ComicPictureCard`).
  final ComicStyle cardStyle;

  /// A dialog's (`ComicDialog`).
  final ComicStyle dialogStyle;

  /// A sheet's (`ComicBottomSheet`, `ComicSheet`, `ComicActionSheet`).
  final ComicStyle sheetStyle;

  /// A menu's (`ComicMenu`, `ComicMenuBar`, `ComicCommand`, a select's list).
  final ComicStyle menuStyle;

  /// A snack bar's (`ComicSnackBar`).
  final ComicStyle snackBarStyle;

  /// A tooltip's (`ComicTooltip`).
  final ComicStyle tooltipStyle;

  /// A badge's (`ComicBadge`).
  final ComicStyle badgeStyle;

  /// An avatar's (`ComicAvatar`, `ComicAvatarGroup`, `ComicPerson`).
  final ComicStyle avatarStyle;

  /// An option's and a time's (`ComicChoiceBox`, a picker's cells).
  final ComicStyle optionStyle;

  /// A number stepper's (`ComicNumberField`'s buttons).
  final ComicStyle stepperStyle;

  /// A date picker's (`ComicDatePicker`, `ComicCalendar`, `ComicDateRangePicker`).
  final ComicStyle datePickerStyle;

  /// A time picker's (`ComicTimePicker`, `ComicWheelPicker`).
  final ComicStyle timePickerStyle;

  /// A list row's (`ComicListTile`, `ComicTimedRow`, `ComicKvRow`, `ComicTotalRow`).
  final ComicStyle listTileStyle;

  /// A list section's (`ComicListSection`, `ComicList`).
  final ComicStyle listSectionStyle;

  /// A table's (`ComicTable`, `ComicDataTable`, `ComicFacts`, `ComicDescriptionList`).
  final ComicStyle tableStyle;

  /// A tree's rows (`ComicTreeView`).
  final ComicStyle treeStyle;

  /// An app bar's (`ComicAppBar`).
  final ComicStyle appBarStyle;

  /// A navigation bar's (`ComicNavigationBar`).
  final ComicStyle navigationBarStyle;

  /// A navigation rail's (`ComicNavigationRail`).
  final ComicStyle navigationRailStyle;

  /// A navigation drawer's (`ComicNavigationDrawer`).
  final ComicStyle navigationDrawerStyle;

  /// A tab bar's (`ComicTabBar`).
  final ComicStyle tabBarStyle;

  /// A breadcrumb trail's (`ComicBreadcrumb`).
  final ComicStyle breadcrumbStyle;

  /// A pagination row's (`ComicPagination`, `ComicPageDots`).
  final ComicStyle paginationStyle;

  /// A step trail's (`ComicStepProgress`).
  final ComicStyle stepProgressStyle;

  /// A banner's (`ComicBanner`, `ComicStatusView`).
  final ComicStyle bannerStyle;

  /// A toast's (`ComicToast`).
  final ComicStyle toastStyle;

  /// A popover's and a hover card's (`ComicPopover`, `ComicHoverCard`).
  final ComicStyle popoverStyle;

  /// A progress indicator's (`ComicCircularProgressIndicator`, `ComicLinearProgressIndicator`, `ComicProgressCells`, `ComicSkeleton`).
  final ComicStyle progressStyle;

  /// A meter's (`ComicMeter`).
  final ComicStyle meterStyle;

  /// A disclosure's (`ComicDisclosure`).
  final ComicStyle disclosureStyle;

  /// A section header's (`ComicSectionHeader`, `ComicPanelHead`).
  final ComicStyle sectionHeaderStyle;

  /// A tag's and a label's (`ComicTag`, `ComicLabel`, `ComicKbd`).
  final ComicStyle tagStyle;

  /// A rule's (`ComicDivider`, `ComicRuled`).
  final ComicStyle dividerStyle;

  /// A timeline's (`ComicTimeline`).
  final ComicStyle timelineStyle;

  /// A chart's (`ComicChart`, its line, area and bar kinds, `ComicSparkline`, the signature charts).
  final ComicStyle chartStyle;

  /// A panel's (`ComicPanel`, `ComicTier`, the signature panels).
  final ComicStyle panelStyle;

  /// A caption box's (`ComicCaption`).
  final ComicStyle captionStyle;

  /// A speech balloon's and a thought's (`ComicBalloon`, `ComicThought`, `ComicSpeech`, `ComicReply`).
  final ComicStyle balloonStyle;

  /// A burst's, a pop's and a stamp's (`ComicBurst`, `ComicPop`, `ComicStamp`).
  final ComicStyle burstStyle;

  /// An empty, loading, error or success state's (`ComicEmptyState`, `ComicLoadingState`, `ComicErrorState`, `ComicSuccessState`).
  final ComicStyle emptyStateStyle;

  /// The page's (`ComicScaffold`, `ComicAppShell`).
  final ComicStyle scaffoldStyle;

  /// A scroll area's bar (`ComicScrollArea`).
  final ComicStyle scrollAreaStyle;

  /// A split button's (`ComicSplitButton`).
  final ComicStyle splitButtonStyle;

  /// A file drop's (`ComicFileUpload`).
  final ComicStyle fileUploadStyle;

  /// A rating's and stars' (`ComicRating`, `ComicStars`).
  final ComicStyle ratingStyle;

  static const List<String> _names = [
    'filledButtonStyle',
    'buttonStyle',
    'textButtonStyle',
    'iconButtonStyle',
    'checkboxStyle',
    'radioStyle',
    'switchStyle',
    'textFieldStyle',
    'chipStyle',
    'sliderStyle',
    'segmentedButtonStyle',
    'cardStyle',
    'dialogStyle',
    'sheetStyle',
    'menuStyle',
    'snackBarStyle',
    'tooltipStyle',
    'badgeStyle',
    'avatarStyle',
    'optionStyle',
    'stepperStyle',
    'datePickerStyle',
    'timePickerStyle',
    'listTileStyle',
    'listSectionStyle',
    'tableStyle',
    'treeStyle',
    'appBarStyle',
    'navigationBarStyle',
    'navigationRailStyle',
    'navigationDrawerStyle',
    'tabBarStyle',
    'breadcrumbStyle',
    'paginationStyle',
    'stepProgressStyle',
    'bannerStyle',
    'toastStyle',
    'popoverStyle',
    'progressStyle',
    'meterStyle',
    'disclosureStyle',
    'sectionHeaderStyle',
    'tagStyle',
    'dividerStyle',
    'timelineStyle',
    'chartStyle',
    'panelStyle',
    'captionStyle',
    'balloonStyle',
    'burstStyle',
    'emptyStateStyle',
    'scaffoldStyle',
    'scrollAreaStyle',
    'splitButtonStyle',
    'fileUploadStyle',
    'ratingStyle',
  ];

  List<ComicStyle> get _all => [
    filledButtonStyle,
    buttonStyle,
    textButtonStyle,
    iconButtonStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    textFieldStyle,
    chipStyle,
    sliderStyle,
    segmentedButtonStyle,
    cardStyle,
    dialogStyle,
    sheetStyle,
    menuStyle,
    snackBarStyle,
    tooltipStyle,
    badgeStyle,
    avatarStyle,
    optionStyle,
    stepperStyle,
    datePickerStyle,
    timePickerStyle,
    listTileStyle,
    listSectionStyle,
    tableStyle,
    treeStyle,
    appBarStyle,
    navigationBarStyle,
    navigationRailStyle,
    navigationDrawerStyle,
    tabBarStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    bannerStyle,
    toastStyle,
    popoverStyle,
    progressStyle,
    meterStyle,
    disclosureStyle,
    sectionHeaderStyle,
    tagStyle,
    dividerStyle,
    timelineStyle,
    chartStyle,
    panelStyle,
    captionStyle,
    balloonStyle,
    burstStyle,
    emptyStateStyle,
    scaffoldStyle,
    scrollAreaStyle,
    splitButtonStyle,
    fileUploadStyle,
    ratingStyle,
  ];

  static ComicComponentThemes _of(List<ComicStyle> s) => ComicComponentThemes(
    filledButtonStyle: s[0],
    buttonStyle: s[1],
    textButtonStyle: s[2],
    iconButtonStyle: s[3],
    checkboxStyle: s[4],
    radioStyle: s[5],
    switchStyle: s[6],
    textFieldStyle: s[7],
    chipStyle: s[8],
    sliderStyle: s[9],
    segmentedButtonStyle: s[10],
    cardStyle: s[11],
    dialogStyle: s[12],
    sheetStyle: s[13],
    menuStyle: s[14],
    snackBarStyle: s[15],
    tooltipStyle: s[16],
    badgeStyle: s[17],
    avatarStyle: s[18],
    optionStyle: s[19],
    stepperStyle: s[20],
    datePickerStyle: s[21],
    timePickerStyle: s[22],
    listTileStyle: s[23],
    listSectionStyle: s[24],
    tableStyle: s[25],
    treeStyle: s[26],
    appBarStyle: s[27],
    navigationBarStyle: s[28],
    navigationRailStyle: s[29],
    navigationDrawerStyle: s[30],
    tabBarStyle: s[31],
    breadcrumbStyle: s[32],
    paginationStyle: s[33],
    stepProgressStyle: s[34],
    bannerStyle: s[35],
    toastStyle: s[36],
    popoverStyle: s[37],
    progressStyle: s[38],
    meterStyle: s[39],
    disclosureStyle: s[40],
    sectionHeaderStyle: s[41],
    tagStyle: s[42],
    dividerStyle: s[43],
    timelineStyle: s[44],
    chartStyle: s[45],
    panelStyle: s[46],
    captionStyle: s[47],
    balloonStyle: s[48],
    burstStyle: s[49],
    emptyStateStyle: s[50],
    scaffoldStyle: s[51],
    scrollAreaStyle: s[52],
    splitButtonStyle: s[53],
    fileUploadStyle: s[54],
    ratingStyle: s[55],
  );

  /// This with the named part themes replaced.
  ComicComponentThemes copyWith({
    ComicStyle? filledButtonStyle,
    ComicStyle? buttonStyle,
    ComicStyle? textButtonStyle,
    ComicStyle? iconButtonStyle,
    ComicStyle? checkboxStyle,
    ComicStyle? radioStyle,
    ComicStyle? switchStyle,
    ComicStyle? textFieldStyle,
    ComicStyle? chipStyle,
    ComicStyle? sliderStyle,
    ComicStyle? segmentedButtonStyle,
    ComicStyle? cardStyle,
    ComicStyle? dialogStyle,
    ComicStyle? sheetStyle,
    ComicStyle? menuStyle,
    ComicStyle? snackBarStyle,
    ComicStyle? tooltipStyle,
    ComicStyle? badgeStyle,
    ComicStyle? avatarStyle,
    ComicStyle? optionStyle,
    ComicStyle? stepperStyle,
    ComicStyle? datePickerStyle,
    ComicStyle? timePickerStyle,
    ComicStyle? listTileStyle,
    ComicStyle? listSectionStyle,
    ComicStyle? tableStyle,
    ComicStyle? treeStyle,
    ComicStyle? appBarStyle,
    ComicStyle? navigationBarStyle,
    ComicStyle? navigationRailStyle,
    ComicStyle? navigationDrawerStyle,
    ComicStyle? tabBarStyle,
    ComicStyle? breadcrumbStyle,
    ComicStyle? paginationStyle,
    ComicStyle? stepProgressStyle,
    ComicStyle? bannerStyle,
    ComicStyle? toastStyle,
    ComicStyle? popoverStyle,
    ComicStyle? progressStyle,
    ComicStyle? meterStyle,
    ComicStyle? disclosureStyle,
    ComicStyle? sectionHeaderStyle,
    ComicStyle? tagStyle,
    ComicStyle? dividerStyle,
    ComicStyle? timelineStyle,
    ComicStyle? chartStyle,
    ComicStyle? panelStyle,
    ComicStyle? captionStyle,
    ComicStyle? balloonStyle,
    ComicStyle? burstStyle,
    ComicStyle? emptyStateStyle,
    ComicStyle? scaffoldStyle,
    ComicStyle? scrollAreaStyle,
    ComicStyle? splitButtonStyle,
    ComicStyle? fileUploadStyle,
    ComicStyle? ratingStyle,
  }) => ComicComponentThemes(
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    snackBarStyle: snackBarStyle ?? this.snackBarStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    optionStyle: optionStyle ?? this.optionStyle,
    stepperStyle: stepperStyle ?? this.stepperStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timePickerStyle: timePickerStyle ?? this.timePickerStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    listSectionStyle: listSectionStyle ?? this.listSectionStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationBarStyle: navigationBarStyle ?? this.navigationBarStyle,
    navigationRailStyle: navigationRailStyle ?? this.navigationRailStyle,
    navigationDrawerStyle: navigationDrawerStyle ?? this.navigationDrawerStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    panelStyle: panelStyle ?? this.panelStyle,
    captionStyle: captionStyle ?? this.captionStyle,
    balloonStyle: balloonStyle ?? this.balloonStyle,
    burstStyle: burstStyle ?? this.burstStyle,
    emptyStateStyle: emptyStateStyle ?? this.emptyStateStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
  );

  /// This with each of [other]'s part themes merged over this one's, property by property ([ComicStyle.merge]): what
  /// [other] sets wins, what it leaves null falls through to this.
  ComicComponentThemes merge(ComicComponentThemes? other) {
    if (other == null) return this;
    final x = _all, y = other._all;
    return _of([for (var i = 0; i < x.length; i++) y[i].merge(x[i])]);
  }

  /// Between [a] and [b], part theme by part theme.
  static ComicComponentThemes lerp(
    ComicComponentThemes a,
    ComicComponentThemes b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    final x = a._all, y = b._all;
    return _of([
      for (var i = 0; i < x.length; i++) ComicStyle.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComicComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < _names.length; i++) {
      properties.add(
        DiagnosticsProperty<ComicStyle>(
          _names[i],
          all[i],
          defaultValue: const ComicStyle(),
        ),
      );
    }
  }
}

/// The states a painted control is in, for its style.
Set<WidgetState> comicStates({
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
