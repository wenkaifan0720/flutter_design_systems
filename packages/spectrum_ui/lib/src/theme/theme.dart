import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/action_bar.dart';
import '../parts/action_button.dart';
import '../parts/action_group.dart';
import '../parts/animated_rows.dart';
import '../parts/app_bar.dart';
import '../parts/arriving_text.dart';
import '../parts/avatar.dart';
import '../parts/badge.dart';
import '../parts/board.dart';
import '../parts/button.dart';
import '../parts/calendar.dart';
import '../parts/card.dart';
import '../parts/carousel.dart';
import '../parts/charts.dart';
import '../parts/chat_bubble.dart';
import '../parts/choices.dart';
import '../parts/code_block.dart';
import '../parts/color_picker.dart';
import '../parts/command_palette.dart';
import '../parts/confirm.dart';
import '../parts/counter.dart';
import '../parts/dialog.dart';
import '../parts/disclosure.dart';
import '../parts/drop_zone.dart';
import '../parts/floating_action_button.dart';
import '../parts/follow_end.dart';
import '../parts/illustrated_message.dart';
import '../parts/image_viewer.dart';
import '../parts/inline_alert.dart';
import '../parts/link.dart';
import '../parts/list.dart';
import '../parts/media.dart';
import '../parts/menu.dart';
import '../parts/meter.dart';
import '../parts/navigation.dart';
import '../parts/pagination.dart';
import '../parts/picker.dart';
import '../parts/pixel_loader.dart';
import '../parts/popover.dart';
import '../parts/progress.dart';
import '../parts/prompt_field.dart';
import '../parts/rating.dart';
import '../parts/refresh_indicator.dart';
import '../parts/reorderable_list.dart';
import '../parts/scroll_area.dart';
import '../parts/section_header.dart';
import '../parts/segmented_control.dart';
import '../parts/select_boxes.dart';
import '../parts/sheet.dart';
import '../parts/skeleton.dart';
import '../parts/slider.dart';
import '../parts/sound_bars.dart';
import '../parts/sparkline.dart';
import '../parts/split_view.dart';
import '../parts/stat.dart';
import '../parts/status_light.dart';
import '../parts/step_progress.dart';
import '../parts/swap.dart';
import '../parts/swipe_actions.dart';
import '../parts/table.dart';
import '../parts/tabs.dart';
import '../parts/tag.dart';
import '../parts/text_field.dart';
import '../parts/timeline.dart';
import '../parts/toast.dart';
import '../parts/toolbar.dart';
import '../parts/tooltip.dart';
import '../parts/tree.dart';
import '../parts/value_pickers.dart';
import '../parts/work_mark.dart';
import 'colors.dart';
import 'palette.dart';
import 'scale.dart';
import 'shape.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// The theme: colours, text styles, corners, sizes, and a style for each kind
/// of component.
///
/// ```dart
/// SpectrumApp(
///   theme: SpectrumThemeData.light(
///     accent: SpectrumHue.indigo,
///     // Buttons as square as the tools, and nothing else.
///     corners: const SpectrumCorners(button: 8),
///   ),
///   home: const Files(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class SpectrumThemeData with Diagnosticable {
  /// A theme with every value given.
  SpectrumThemeData({
    required this.colors,
    required this.textTheme,
    this.corners = const SpectrumCorners(),
    this.outlinedButtons = const {},
    SpectrumDevice? device,
    @Deprecated('Use device. It goes in 2.0.') SpectrumScale? scale,
    RawGlyphs? glyphs,
    this.buttonStyle,
    this.actionButtonStyle,
    this.toggleButtonStyle,
    this.progressStyle,
    this.textFieldStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.pickerStyle,
    this.menuStyle,
    this.popoverStyle,
    this.tabStyle,
    this.segmentedStyle,
    this.dialogStyle,
    this.cardStyle,
    this.listStyle,
    this.listTileStyle,
    this.toastStyle,
    this.linkStyle,
    this.badgeStyle,
    this.statusLightStyle,
    this.avatarStyle,
    this.meterStyle,
    this.tagStyle,
    this.tooltipStyle,
    this.inlineAlertStyle,
    this.disclosureStyle,
    this.illustratedMessageStyle,
    this.dropZoneStyle,
    this.skeletonStyle,
    this.counterStyle,
    this.mediaStyle,
    this.selectBoxStyle,
    this.calendarStyle,
    this.sliderStyle,
    this.colorPickerStyle,
    this.tableStyle,
    this.treeStyle,
    this.timelineStyle,
    this.statStyle,
    this.stepProgressStyle,
    this.paginationStyle,
    this.pageDotsStyle,
    this.ratingStyle,
    this.toolbarStyle,
    this.splitViewStyle,
    this.sectionHeaderStyle,
    this.sparklineStyle,
    this.navigationStyle,
    this.appBarStyle,
    this.sheetStyle,
    this.floatingActionButtonStyle,
    this.commandPaletteStyle,
    this.followEndStyle,
    this.swipeActionsStyle,
    this.reorderableListStyle,
    this.refreshIndicatorStyle,
    this.carouselStyle,
    this.scrollAreaStyle,
    this.swapStyle,
    this.animatedRowsStyle,
    this.chartStyle,
    this.pixelLoaderStyle,
    this.promptFieldStyle,
    this.chatBubbleStyle,
    this.workMarkStyle,
    this.arrivingTextStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.valuePickerStyle,
    this.actionBarStyle,
    this.confirmStyle,
    this.boardStyle,
    this.imageViewerStyle,
  }) : device = device ?? _deviceOf(scale),
       glyphs = glyphs ?? spectrumGlyphs;

  static SpectrumDevice? _deviceOf(SpectrumScale? scale) => switch (scale) {
    null => null,
    SpectrumScale.medium => SpectrumDevice.desktop,
    SpectrumScale.large => SpectrumDevice.mobile,
  };

  /// The light theme.
  ///
  /// Give [accent] for one of the hues, or [accentColor] for your own colour,
  /// not both. [typeface] replaces the bundled font. With [device] the size is
  /// the same on every device; without it, it fits the device.
  factory SpectrumThemeData.light({
    SpectrumHue? accent,
    Color? accentColor,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    SpectrumCorners corners = const SpectrumCorners(),
    Set<SpectrumButtonVariant> outlinedButtons = const {},
    SpectrumDevice? device,
    @Deprecated('Use device. It goes in 2.0.') SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
    SpectrumStyle? pickerStyle,
    SpectrumStyle? menuStyle,
    SpectrumStyle? popoverStyle,
    SpectrumStyle? tabStyle,
    SpectrumStyle? segmentedStyle,
    SpectrumStyle? dialogStyle,
    SpectrumStyle? cardStyle,
    SpectrumStyle? listStyle,
    SpectrumStyle? listTileStyle,
    SpectrumStyle? toastStyle,
    SpectrumStyle? linkStyle,
    SpectrumStyle? badgeStyle,
    SpectrumStyle? statusLightStyle,
    SpectrumStyle? avatarStyle,
    SpectrumStyle? meterStyle,
    SpectrumStyle? tagStyle,
    SpectrumStyle? tooltipStyle,
    SpectrumStyle? inlineAlertStyle,
    SpectrumStyle? disclosureStyle,
    SpectrumStyle? illustratedMessageStyle,
    SpectrumStyle? dropZoneStyle,
    SpectrumStyle? skeletonStyle,
    SpectrumStyle? counterStyle,
    SpectrumStyle? mediaStyle,
    SpectrumStyle? selectBoxStyle,
    SpectrumStyle? calendarStyle,
    SpectrumStyle? sliderStyle,
    SpectrumStyle? colorPickerStyle,
    SpectrumStyle? tableStyle,
    SpectrumStyle? treeStyle,
    SpectrumStyle? timelineStyle,
    SpectrumStyle? statStyle,
    SpectrumStyle? stepProgressStyle,
    SpectrumStyle? paginationStyle,
    SpectrumStyle? pageDotsStyle,
    SpectrumStyle? ratingStyle,
    SpectrumStyle? toolbarStyle,
    SpectrumStyle? splitViewStyle,
    SpectrumStyle? sectionHeaderStyle,
    SpectrumStyle? sparklineStyle,
    SpectrumStyle? navigationStyle,
    SpectrumStyle? appBarStyle,
    SpectrumStyle? sheetStyle,
    SpectrumStyle? floatingActionButtonStyle,
    SpectrumStyle? commandPaletteStyle,
    SpectrumStyle? followEndStyle,
    SpectrumStyle? swipeActionsStyle,
    SpectrumStyle? reorderableListStyle,
    SpectrumStyle? refreshIndicatorStyle,
    SpectrumStyle? carouselStyle,
    SpectrumStyle? scrollAreaStyle,
    SpectrumStyle? swapStyle,
    SpectrumStyle? animatedRowsStyle,
    SpectrumStyle? chartStyle,
    SpectrumStyle? pixelLoaderStyle,
    SpectrumStyle? promptFieldStyle,
    SpectrumStyle? chatBubbleStyle,
    SpectrumStyle? workMarkStyle,
    SpectrumStyle? arrivingTextStyle,
    SpectrumStyle? codeBlockStyle,
    SpectrumStyle? soundBarsStyle,
    SpectrumStyle? valuePickerStyle,
    SpectrumStyle? actionBarStyle,
    SpectrumStyle? confirmStyle,
    SpectrumStyle? boardStyle,
    SpectrumStyle? imageViewerStyle,
  }) {
    assert(
      accent == null || accentColor == null,
      'Give a hue or a colour, not both.',
    );
    final own = SpectrumColors.light;
    final colors = accentColor != null
        ? own.withAccent(SpectrumRamp.from(accentColor))
        : accent != null
        ? own.withAccent(own.palette[accent])
        : own;
    return SpectrumThemeData(
      colors: colors,
      textTheme: SpectrumTextTheme.from(
        colors,
        typeface: typeface ?? SpectrumTextTheme.frameSans,
        codeTypeface: codeTypeface ?? SpectrumTextTheme.frameCode,
        scale: (device ?? _deviceOf(scale) ?? SpectrumDevice.desktop).scale,
      ),
      corners: corners,
      outlinedButtons: outlinedButtons,
      device: device ?? _deviceOf(scale),
      glyphs: glyphs,
      buttonStyle: buttonStyle,
      actionButtonStyle: actionButtonStyle,
      toggleButtonStyle: toggleButtonStyle,
      progressStyle: progressStyle,
      textFieldStyle: textFieldStyle,
      checkboxStyle: checkboxStyle,
      radioStyle: radioStyle,
      switchStyle: switchStyle,
      pickerStyle: pickerStyle,
      menuStyle: menuStyle,
      popoverStyle: popoverStyle,
      tabStyle: tabStyle,
      segmentedStyle: segmentedStyle,
      dialogStyle: dialogStyle,
      cardStyle: cardStyle,
      listStyle: listStyle,
      listTileStyle: listTileStyle,
      toastStyle: toastStyle,
      linkStyle: linkStyle,
      badgeStyle: badgeStyle,
      statusLightStyle: statusLightStyle,
      avatarStyle: avatarStyle,
      meterStyle: meterStyle,
      tagStyle: tagStyle,
      tooltipStyle: tooltipStyle,
      inlineAlertStyle: inlineAlertStyle,
      disclosureStyle: disclosureStyle,
      illustratedMessageStyle: illustratedMessageStyle,
      dropZoneStyle: dropZoneStyle,
      skeletonStyle: skeletonStyle,
      counterStyle: counterStyle,
      mediaStyle: mediaStyle,
      selectBoxStyle: selectBoxStyle,
      calendarStyle: calendarStyle,
      sliderStyle: sliderStyle,
      colorPickerStyle: colorPickerStyle,
      tableStyle: tableStyle,
      treeStyle: treeStyle,
      timelineStyle: timelineStyle,
      statStyle: statStyle,
      stepProgressStyle: stepProgressStyle,
      paginationStyle: paginationStyle,
      pageDotsStyle: pageDotsStyle,
      ratingStyle: ratingStyle,
      toolbarStyle: toolbarStyle,
      splitViewStyle: splitViewStyle,
      sectionHeaderStyle: sectionHeaderStyle,
      sparklineStyle: sparklineStyle,
      navigationStyle: navigationStyle,
      appBarStyle: appBarStyle,
      sheetStyle: sheetStyle,
      floatingActionButtonStyle: floatingActionButtonStyle,
      commandPaletteStyle: commandPaletteStyle,
      followEndStyle: followEndStyle,
      swipeActionsStyle: swipeActionsStyle,
      reorderableListStyle: reorderableListStyle,
      refreshIndicatorStyle: refreshIndicatorStyle,
      carouselStyle: carouselStyle,
      scrollAreaStyle: scrollAreaStyle,
      swapStyle: swapStyle,
      animatedRowsStyle: animatedRowsStyle,
      chartStyle: chartStyle,
      pixelLoaderStyle: pixelLoaderStyle,
      promptFieldStyle: promptFieldStyle,
      chatBubbleStyle: chatBubbleStyle,
      workMarkStyle: workMarkStyle,
      arrivingTextStyle: arrivingTextStyle,
      codeBlockStyle: codeBlockStyle,
      soundBarsStyle: soundBarsStyle,
      valuePickerStyle: valuePickerStyle,
      actionBarStyle: actionBarStyle,
      confirmStyle: confirmStyle,
      boardStyle: boardStyle,
      imageViewerStyle: imageViewerStyle,
    );
  }

  /// The dark theme, with the same parameters as [SpectrumThemeData.light].
  factory SpectrumThemeData.dark({
    SpectrumHue? accent,
    Color? accentColor,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    SpectrumCorners corners = const SpectrumCorners(),
    Set<SpectrumButtonVariant> outlinedButtons = const {},
    SpectrumDevice? device,
    @Deprecated('Use device. It goes in 2.0.') SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
    SpectrumStyle? pickerStyle,
    SpectrumStyle? menuStyle,
    SpectrumStyle? popoverStyle,
    SpectrumStyle? tabStyle,
    SpectrumStyle? segmentedStyle,
    SpectrumStyle? dialogStyle,
    SpectrumStyle? cardStyle,
    SpectrumStyle? listStyle,
    SpectrumStyle? listTileStyle,
    SpectrumStyle? toastStyle,
    SpectrumStyle? linkStyle,
    SpectrumStyle? badgeStyle,
    SpectrumStyle? statusLightStyle,
    SpectrumStyle? avatarStyle,
    SpectrumStyle? meterStyle,
    SpectrumStyle? tagStyle,
    SpectrumStyle? tooltipStyle,
    SpectrumStyle? inlineAlertStyle,
    SpectrumStyle? disclosureStyle,
    SpectrumStyle? illustratedMessageStyle,
    SpectrumStyle? dropZoneStyle,
    SpectrumStyle? skeletonStyle,
    SpectrumStyle? counterStyle,
    SpectrumStyle? mediaStyle,
    SpectrumStyle? selectBoxStyle,
    SpectrumStyle? calendarStyle,
    SpectrumStyle? sliderStyle,
    SpectrumStyle? colorPickerStyle,
    SpectrumStyle? tableStyle,
    SpectrumStyle? treeStyle,
    SpectrumStyle? timelineStyle,
    SpectrumStyle? statStyle,
    SpectrumStyle? stepProgressStyle,
    SpectrumStyle? paginationStyle,
    SpectrumStyle? pageDotsStyle,
    SpectrumStyle? ratingStyle,
    SpectrumStyle? toolbarStyle,
    SpectrumStyle? splitViewStyle,
    SpectrumStyle? sectionHeaderStyle,
    SpectrumStyle? sparklineStyle,
    SpectrumStyle? navigationStyle,
    SpectrumStyle? appBarStyle,
    SpectrumStyle? sheetStyle,
    SpectrumStyle? floatingActionButtonStyle,
    SpectrumStyle? commandPaletteStyle,
    SpectrumStyle? followEndStyle,
    SpectrumStyle? swipeActionsStyle,
    SpectrumStyle? reorderableListStyle,
    SpectrumStyle? refreshIndicatorStyle,
    SpectrumStyle? carouselStyle,
    SpectrumStyle? scrollAreaStyle,
    SpectrumStyle? swapStyle,
    SpectrumStyle? animatedRowsStyle,
    SpectrumStyle? chartStyle,
    SpectrumStyle? pixelLoaderStyle,
    SpectrumStyle? promptFieldStyle,
    SpectrumStyle? chatBubbleStyle,
    SpectrumStyle? workMarkStyle,
    SpectrumStyle? arrivingTextStyle,
    SpectrumStyle? codeBlockStyle,
    SpectrumStyle? soundBarsStyle,
    SpectrumStyle? valuePickerStyle,
    SpectrumStyle? actionBarStyle,
    SpectrumStyle? confirmStyle,
    SpectrumStyle? boardStyle,
    SpectrumStyle? imageViewerStyle,
  }) {
    assert(
      accent == null || accentColor == null,
      'Give a hue or a colour, not both.',
    );
    final own = SpectrumColors.dark;
    final colors = accentColor != null
        ? own.withAccent(SpectrumRamp.from(accentColor, dark: true))
        : accent != null
        ? own.withAccent(own.palette[accent])
        : own;
    return SpectrumThemeData(
      colors: colors,
      textTheme: SpectrumTextTheme.from(
        colors,
        typeface: typeface ?? SpectrumTextTheme.frameSans,
        codeTypeface: codeTypeface ?? SpectrumTextTheme.frameCode,
        scale: (device ?? _deviceOf(scale) ?? SpectrumDevice.desktop).scale,
      ),
      corners: corners,
      outlinedButtons: outlinedButtons,
      device: device ?? _deviceOf(scale),
      glyphs: glyphs,
      buttonStyle: buttonStyle,
      actionButtonStyle: actionButtonStyle,
      toggleButtonStyle: toggleButtonStyle,
      progressStyle: progressStyle,
      textFieldStyle: textFieldStyle,
      checkboxStyle: checkboxStyle,
      radioStyle: radioStyle,
      switchStyle: switchStyle,
      pickerStyle: pickerStyle,
      menuStyle: menuStyle,
      popoverStyle: popoverStyle,
      tabStyle: tabStyle,
      segmentedStyle: segmentedStyle,
      dialogStyle: dialogStyle,
      cardStyle: cardStyle,
      listStyle: listStyle,
      listTileStyle: listTileStyle,
      toastStyle: toastStyle,
      linkStyle: linkStyle,
      badgeStyle: badgeStyle,
      statusLightStyle: statusLightStyle,
      avatarStyle: avatarStyle,
      meterStyle: meterStyle,
      tagStyle: tagStyle,
      tooltipStyle: tooltipStyle,
      inlineAlertStyle: inlineAlertStyle,
      disclosureStyle: disclosureStyle,
      illustratedMessageStyle: illustratedMessageStyle,
      dropZoneStyle: dropZoneStyle,
      skeletonStyle: skeletonStyle,
      counterStyle: counterStyle,
      mediaStyle: mediaStyle,
      selectBoxStyle: selectBoxStyle,
      calendarStyle: calendarStyle,
      sliderStyle: sliderStyle,
      colorPickerStyle: colorPickerStyle,
      tableStyle: tableStyle,
      treeStyle: treeStyle,
      timelineStyle: timelineStyle,
      statStyle: statStyle,
      stepProgressStyle: stepProgressStyle,
      paginationStyle: paginationStyle,
      pageDotsStyle: pageDotsStyle,
      ratingStyle: ratingStyle,
      toolbarStyle: toolbarStyle,
      splitViewStyle: splitViewStyle,
      sectionHeaderStyle: sectionHeaderStyle,
      sparklineStyle: sparklineStyle,
      navigationStyle: navigationStyle,
      appBarStyle: appBarStyle,
      sheetStyle: sheetStyle,
      floatingActionButtonStyle: floatingActionButtonStyle,
      commandPaletteStyle: commandPaletteStyle,
      followEndStyle: followEndStyle,
      swipeActionsStyle: swipeActionsStyle,
      reorderableListStyle: reorderableListStyle,
      refreshIndicatorStyle: refreshIndicatorStyle,
      carouselStyle: carouselStyle,
      scrollAreaStyle: scrollAreaStyle,
      swapStyle: swapStyle,
      animatedRowsStyle: animatedRowsStyle,
      chartStyle: chartStyle,
      pixelLoaderStyle: pixelLoaderStyle,
      promptFieldStyle: promptFieldStyle,
      chatBubbleStyle: chatBubbleStyle,
      workMarkStyle: workMarkStyle,
      arrivingTextStyle: arrivingTextStyle,
      codeBlockStyle: codeBlockStyle,
      soundBarsStyle: soundBarsStyle,
      valuePickerStyle: valuePickerStyle,
      actionBarStyle: actionBarStyle,
      confirmStyle: confirmStyle,
      boardStyle: boardStyle,
      imageViewerStyle: imageViewerStyle,
    );
  }

  /// The colours.
  final SpectrumColors colors;

  /// The text styles.
  final SpectrumTextTheme textTheme;

  /// The corners of the components.
  final SpectrumCorners corners;

  /// The kinds of [SpectrumButton] and [SpectrumSplitButton] that have only a
  /// border, unless a button sets [SpectrumButton.fillStyle]; the others are
  /// filled. In the first version of Spectrum it was the main button:
  ///
  /// ```dart
  /// SpectrumThemeData.light(
  ///   outlinedButtons: const {
  ///     SpectrumButtonVariant.primary,
  ///     SpectrumButtonVariant.secondary,
  ///     SpectrumButtonVariant.negative,
  ///   },
  /// )
  /// ```
  final Set<SpectrumButtonVariant> outlinedButtons;

  /// The device that the components are made for, which sets the size of
  /// everything: [SpectrumDevice.desktop] or [SpectrumDevice.mobile]. When null,
  /// it is the one that the app runs on.
  final SpectrumDevice? device;

  /// The size of everything that [device] sets.
  @Deprecated('Use device. It goes in 2.0.')
  SpectrumScale? get scale => device?.scale;

  /// The icons of the components, such as the one to close.
  final RawGlyphs glyphs;

  /// The style of every [SpectrumButton].
  final SpectrumStyle? buttonStyle;

  /// The style of every [SpectrumActionButton] and [SpectrumCloseButton].
  final SpectrumStyle? actionButtonStyle;

  /// The style of every [SpectrumToggleButton] and [SpectrumToggleButtonGroup].
  final SpectrumStyle? toggleButtonStyle;

  /// The style of every [SpectrumProgressBar] and [SpectrumProgressCircle].
  final SpectrumStyle? progressStyle;

  /// The style of every [SpectrumTextField] and [SpectrumSearchField].
  final SpectrumStyle? textFieldStyle;

  /// The style of every [SpectrumCheckbox].
  final SpectrumStyle? checkboxStyle;

  /// The style of every [SpectrumRadio].
  final SpectrumStyle? radioStyle;

  /// The style of every [SpectrumSwitch].
  final SpectrumStyle? switchStyle;

  /// The style of every [SpectrumPicker].
  final SpectrumStyle? pickerStyle;

  /// The style of every menu, such as those of a [SpectrumMenu] and a
  /// [SpectrumPicker].
  final SpectrumStyle? menuStyle;

  /// The style of every [SpectrumPopover] and [SpectrumHoverCard].
  final SpectrumStyle? popoverStyle;

  /// The style of every [SpectrumTabs].
  final SpectrumStyle? tabStyle;

  /// The style of every [SpectrumSegmentedControl].
  final SpectrumStyle? segmentedStyle;

  /// The style of every [SpectrumDialog].
  final SpectrumStyle? dialogStyle;

  /// The style of every [SpectrumCard].
  final SpectrumStyle? cardStyle;

  /// The style of every [SpectrumList].
  final SpectrumStyle? listStyle;

  /// The style of every [SpectrumListTile].
  final SpectrumStyle? listTileStyle;

  /// The style of every toast of a [SpectrumToaster].
  final SpectrumStyle? toastStyle;

  /// The style of every [SpectrumLink].
  final SpectrumStyle? linkStyle;

  /// The style of every [SpectrumBadge] and [SpectrumNotificationBadge].
  final SpectrumStyle? badgeStyle;

  /// The style of every [SpectrumStatusLight].
  final SpectrumStyle? statusLightStyle;

  /// The style of every [SpectrumAvatar].
  final SpectrumStyle? avatarStyle;

  /// The style of every [SpectrumMeter].
  final SpectrumStyle? meterStyle;

  /// The style of every [SpectrumTag].
  final SpectrumStyle? tagStyle;

  /// The style of every [SpectrumTooltip].
  final SpectrumStyle? tooltipStyle;

  /// The style of every [SpectrumInlineAlert].
  final SpectrumStyle? inlineAlertStyle;

  /// The style of the title of every [SpectrumDisclosure].
  final SpectrumStyle? disclosureStyle;

  /// The style of every [SpectrumIllustratedMessage].
  final SpectrumStyle? illustratedMessageStyle;

  /// The style of every [SpectrumDropZone].
  final SpectrumStyle? dropZoneStyle;

  /// The style of every [SpectrumSkeleton].
  final SpectrumStyle? skeletonStyle;

  /// The style of every [SpectrumCounter].
  final SpectrumStyle? counterStyle;

  /// The style of every [SpectrumMedia].
  final SpectrumStyle? mediaStyle;

  /// The style of every box of a [SpectrumSelectBoxes].
  final SpectrumStyle? selectBoxStyle;

  /// The style of every [SpectrumCalendar], also of the one that a date field
  /// opens.
  final SpectrumStyle? calendarStyle;

  /// The style of every [SpectrumSlider] and [SpectrumRangeSlider].
  final SpectrumStyle? sliderStyle;

  /// The style of every [SpectrumColorPicker].
  final SpectrumStyle? colorPickerStyle;

  /// The style of every [SpectrumTable], [SpectrumDataTable] and
  /// [SpectrumDataGrid].
  final SpectrumStyle? tableStyle;

  /// The style of every [SpectrumTree].
  final SpectrumStyle? treeStyle;

  /// The style of every [SpectrumTimeline].
  final SpectrumStyle? timelineStyle;

  /// The style of every [SpectrumStat].
  final SpectrumStyle? statStyle;

  /// The style of every [SpectrumStepProgress].
  final SpectrumStyle? stepProgressStyle;

  /// The style of every [SpectrumPagination].
  final SpectrumStyle? paginationStyle;

  /// The style of every [SpectrumPageDots].
  final SpectrumStyle? pageDotsStyle;

  /// The style of every [SpectrumRating].
  final SpectrumStyle? ratingStyle;

  /// The style of every [SpectrumToolbar].
  final SpectrumStyle? toolbarStyle;

  /// The style of the handle of every [SpectrumSplitView].
  final SpectrumStyle? splitViewStyle;

  /// The style of every [SpectrumSectionHeader].
  final SpectrumStyle? sectionHeaderStyle;

  /// The style of every [SpectrumSparkline].
  final SpectrumStyle? sparklineStyle;

  /// The style of the items of every [SpectrumScaffold],
  /// [SpectrumNavigationBar] and [SpectrumSideNavigation].
  final SpectrumStyle? navigationStyle;

  /// The style of every [SpectrumAppBar] and [SpectrumSliverAppBar].
  final SpectrumStyle? appBarStyle;

  /// The style of every [SpectrumSheet] and [SpectrumSideSheet].
  final SpectrumStyle? sheetStyle;

  /// The style of every [SpectrumFloatingActionButton].
  final SpectrumStyle? floatingActionButtonStyle;

  /// The style of every [SpectrumCommandPalette].
  final SpectrumStyle? commandPaletteStyle;

  /// The style of the button of every [SpectrumFollowEnd].
  final SpectrumStyle? followEndStyle;

  /// The style of every action of a [SpectrumSwipeActions].
  final SpectrumStyle? swipeActionsStyle;

  /// The style of the rows of every [SpectrumReorderableList].
  final SpectrumStyle? reorderableListStyle;

  /// The style of every [SpectrumRefreshIndicator].
  final SpectrumStyle? refreshIndicatorStyle;

  /// The style of every [SpectrumCarousel].
  final SpectrumStyle? carouselStyle;

  /// The style of the scroll bar of every [SpectrumScrollArea].
  final SpectrumStyle? scrollAreaStyle;

  /// The style of every [SpectrumSwap].
  final SpectrumStyle? swapStyle;

  /// The style of every [SpectrumAnimatedRows].
  final SpectrumStyle? animatedRowsStyle;

  /// The style of every chart, such as a [SpectrumLineChart].
  final SpectrumStyle? chartStyle;

  /// The style of every [SpectrumPixelLoader].
  final SpectrumStyle? pixelLoaderStyle;

  /// The style of every [SpectrumPromptField].
  final SpectrumStyle? promptFieldStyle;

  /// The style of every [SpectrumChatBubble].
  final SpectrumStyle? chatBubbleStyle;

  /// The style of every [SpectrumWorkMark].
  final SpectrumStyle? workMarkStyle;

  /// The style of every [SpectrumArrivingText].
  final SpectrumStyle? arrivingTextStyle;

  /// The style of every [SpectrumCodeBlock].
  final SpectrumStyle? codeBlockStyle;

  /// The style of every [SpectrumSoundBars].
  final SpectrumStyle? soundBarsStyle;

  /// The style of every [SpectrumWheelPicker], [SpectrumRulerPicker] and
  /// [SpectrumDialPicker].
  final SpectrumStyle? valuePickerStyle;

  /// The style of every [SpectrumActionBar].
  final SpectrumStyle? actionBarStyle;

  /// The style of every [SpectrumSlideToConfirm] and [SpectrumHoldToConfirm].
  final SpectrumStyle? confirmStyle;

  /// The style of every card of a [SpectrumBoard].
  final SpectrumStyle? boardStyle;

  /// The style of the buttons of every image viewer, which a
  /// [SpectrumThumbnail] or showSpectrumImageViewer opens.
  final SpectrumStyle? imageViewerStyle;

  /// Whether this is a dark theme.
  bool get isDark => colors.isDark;

  /// A copy with the values you give. New [colors] also change the colours of
  /// the text styles, unless you give a [textTheme] too.
  SpectrumThemeData copyWith({
    SpectrumColors? colors,
    SpectrumTextTheme? textTheme,
    SpectrumCorners? corners,
    Set<SpectrumButtonVariant>? outlinedButtons,
    SpectrumDevice? device,
    @Deprecated('Use device. It goes in 2.0.') SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
    SpectrumStyle? pickerStyle,
    SpectrumStyle? menuStyle,
    SpectrumStyle? popoverStyle,
    SpectrumStyle? tabStyle,
    SpectrumStyle? segmentedStyle,
    SpectrumStyle? dialogStyle,
    SpectrumStyle? cardStyle,
    SpectrumStyle? listStyle,
    SpectrumStyle? listTileStyle,
    SpectrumStyle? toastStyle,
    SpectrumStyle? linkStyle,
    SpectrumStyle? badgeStyle,
    SpectrumStyle? statusLightStyle,
    SpectrumStyle? avatarStyle,
    SpectrumStyle? meterStyle,
    SpectrumStyle? tagStyle,
    SpectrumStyle? tooltipStyle,
    SpectrumStyle? inlineAlertStyle,
    SpectrumStyle? disclosureStyle,
    SpectrumStyle? illustratedMessageStyle,
    SpectrumStyle? dropZoneStyle,
    SpectrumStyle? skeletonStyle,
    SpectrumStyle? counterStyle,
    SpectrumStyle? mediaStyle,
    SpectrumStyle? selectBoxStyle,
    SpectrumStyle? calendarStyle,
    SpectrumStyle? sliderStyle,
    SpectrumStyle? colorPickerStyle,
    SpectrumStyle? tableStyle,
    SpectrumStyle? treeStyle,
    SpectrumStyle? timelineStyle,
    SpectrumStyle? statStyle,
    SpectrumStyle? stepProgressStyle,
    SpectrumStyle? paginationStyle,
    SpectrumStyle? pageDotsStyle,
    SpectrumStyle? ratingStyle,
    SpectrumStyle? toolbarStyle,
    SpectrumStyle? splitViewStyle,
    SpectrumStyle? sectionHeaderStyle,
    SpectrumStyle? sparklineStyle,
    SpectrumStyle? navigationStyle,
    SpectrumStyle? appBarStyle,
    SpectrumStyle? sheetStyle,
    SpectrumStyle? floatingActionButtonStyle,
    SpectrumStyle? commandPaletteStyle,
    SpectrumStyle? followEndStyle,
    SpectrumStyle? swipeActionsStyle,
    SpectrumStyle? reorderableListStyle,
    SpectrumStyle? refreshIndicatorStyle,
    SpectrumStyle? carouselStyle,
    SpectrumStyle? scrollAreaStyle,
    SpectrumStyle? swapStyle,
    SpectrumStyle? animatedRowsStyle,
    SpectrumStyle? chartStyle,
    SpectrumStyle? pixelLoaderStyle,
    SpectrumStyle? promptFieldStyle,
    SpectrumStyle? chatBubbleStyle,
    SpectrumStyle? workMarkStyle,
    SpectrumStyle? arrivingTextStyle,
    SpectrumStyle? codeBlockStyle,
    SpectrumStyle? soundBarsStyle,
    SpectrumStyle? valuePickerStyle,
    SpectrumStyle? actionBarStyle,
    SpectrumStyle? confirmStyle,
    SpectrumStyle? boardStyle,
    SpectrumStyle? imageViewerStyle,
  }) => SpectrumThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : spectrumRecolored(this.textTheme, this.colors, colors)),
    corners: corners ?? this.corners,
    outlinedButtons: outlinedButtons ?? this.outlinedButtons,
    device: device ?? _deviceOf(scale) ?? this.device,
    glyphs: glyphs ?? this.glyphs,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    actionButtonStyle: actionButtonStyle ?? this.actionButtonStyle,
    toggleButtonStyle: toggleButtonStyle ?? this.toggleButtonStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    pickerStyle: pickerStyle ?? this.pickerStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listStyle: listStyle ?? this.listStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    statusLightStyle: statusLightStyle ?? this.statusLightStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    inlineAlertStyle: inlineAlertStyle ?? this.inlineAlertStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    illustratedMessageStyle:
        illustratedMessageStyle ?? this.illustratedMessageStyle,
    dropZoneStyle: dropZoneStyle ?? this.dropZoneStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    selectBoxStyle: selectBoxStyle ?? this.selectBoxStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    statStyle: statStyle ?? this.statStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    sparklineStyle: sparklineStyle ?? this.sparklineStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    floatingActionButtonStyle:
        floatingActionButtonStyle ?? this.floatingActionButtonStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    pixelLoaderStyle: pixelLoaderStyle ?? this.pixelLoaderStyle,
    promptFieldStyle: promptFieldStyle ?? this.promptFieldStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    valuePickerStyle: valuePickerStyle ?? this.valuePickerStyle,
    actionBarStyle: actionBarStyle ?? this.actionBarStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
  );

  /// Between [a] and [b], to animate a change of theme.
  static SpectrumThemeData lerp(
    SpectrumThemeData a,
    SpectrumThemeData b,
    double t,
  ) => identical(a, b)
      ? a
      : (t < 0.5 ? a : b).copyWith(
          colors: SpectrumColors.lerp(a.colors, b.colors, t),
          textTheme: SpectrumTextTheme.lerp(a.textTheme, b.textTheme, t),
          corners: SpectrumCorners.lerp(a.corners, b.corners, t),
        );

  List<Object?> get _all => [
    colors,
    textTheme,
    corners,
    device,
    glyphs,
    buttonStyle,
    actionButtonStyle,
    toggleButtonStyle,
    progressStyle,
    textFieldStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    pickerStyle,
    menuStyle,
    popoverStyle,
    tabStyle,
    segmentedStyle,
    dialogStyle,
    cardStyle,
    listStyle,
    listTileStyle,
    toastStyle,
    linkStyle,
    badgeStyle,
    statusLightStyle,
    avatarStyle,
    meterStyle,
    tagStyle,
    tooltipStyle,
    inlineAlertStyle,
    disclosureStyle,
    illustratedMessageStyle,
    dropZoneStyle,
    skeletonStyle,
    counterStyle,
    mediaStyle,
    selectBoxStyle,
    calendarStyle,
    sliderStyle,
    colorPickerStyle,
    tableStyle,
    treeStyle,
    timelineStyle,
    statStyle,
    stepProgressStyle,
    paginationStyle,
    pageDotsStyle,
    ratingStyle,
    toolbarStyle,
    splitViewStyle,
    sectionHeaderStyle,
    sparklineStyle,
    navigationStyle,
    appBarStyle,
    sheetStyle,
    floatingActionButtonStyle,
    commandPaletteStyle,
    followEndStyle,
    swipeActionsStyle,
    reorderableListStyle,
    refreshIndicatorStyle,
    carouselStyle,
    scrollAreaStyle,
    swapStyle,
    animatedRowsStyle,
    chartStyle,
    pixelLoaderStyle,
    promptFieldStyle,
    chatBubbleStyle,
    workMarkStyle,
    arrivingTextStyle,
    codeBlockStyle,
    soundBarsStyle,
    valuePickerStyle,
    actionBarStyle,
    confirmStyle,
    boardStyle,
    imageViewerStyle,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumThemeData &&
          setEquals(other.outlinedButtons, outlinedButtons) &&
          listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(outlinedButtons),
    Object.hashAll(_all),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<SpectrumColors>('colors', colors))
      ..add(DiagnosticsProperty<SpectrumCorners>('corners', corners))
      ..add(
        IterableProperty<SpectrumButtonVariant>(
          'outlinedButtons',
          outlinedButtons,
          defaultValue: const <SpectrumButtonVariant>{},
        ),
      )
      ..add(EnumProperty<SpectrumDevice>('device', device, defaultValue: null));
  }
}

/// Gives the components below it a theme. A [SpectrumApp] has one already.
///
/// {@category Theme}
class SpectrumTheme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const SpectrumTheme({super.key, required this.data, required this.child});

  /// The theme.
  final SpectrumThemeData data;

  /// The widget that gets the theme.
  final Widget child;

  /// The least area that can be pressed: 40 by 40 for touch, 24 by 24 for a
  /// mouse. A smaller component can be pressed next to it too. To change it,
  /// put a `RawTapTargetScope` above the theme:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: SpectrumApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final SpectrumThemeData _fallback = SpectrumThemeData.light();

  /// The theme above [context]; the light one when there is none.
  static SpectrumThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context]; null when there is none.
  static SpectrumThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SpectrumScope>()?.data;

  /// The icon [glyph] of the theme above [context].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final sized = spectrumAt(
      this.data,
      this.data.device?.scale ?? SpectrumScale.of(context),
    );
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? spectrumStrong(sized)
        : sized;
    final themed = _SpectrumScope(
      given: this.data,
      data: data,
      child: SpectrumDefaults(data: data, child: child),
    );
    final targets = RawTapTargets.maybeOf(context) ?? tapTargets;
    return RawTapTargetScope(
      // What is made for a finger is as large to press with a mouse.
      targets: this.data.device == SpectrumDevice.mobile
          ? targets.copyWith(pointer: targets.touch)
          : targets,
      child: themed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SpectrumThemeData>('data', data));
  }
}

/// Sets the style of text and icons that have none of their own.
class SpectrumDefaults extends StatelessWidget {
  /// Sets the text and icon styles of [data] for [child].
  const SpectrumDefaults({super.key, required this.data, required this.child});

  /// The theme.
  final SpectrumThemeData data;

  /// The widget that gets them.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    return IconTheme(
      data: IconThemeData(
        color: colors.body,
        size: 20 * data.textTheme.scale.factor,
        applyTextScaling: true,
      ),
      child: DefaultSelectionStyle(
        cursorColor: colors.body,
        selectionColor: colors.accent[selectionStep(colors)],
        child: DefaultTextStyle(
          style: data.textTheme.ui.m,
          child: RawTypefaceScope.merge(
            typefaces: [data.textTheme.typeface, data.textTheme.codeTypeface],
            child: child,
          ),
        ),
      ),
    );
  }

  /// The step of the accent for the background of selected text.
  static int selectionStep(SpectrumColors colors) => colors.isDark ? 500 : 300;
}

class _SpectrumScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _SpectrumScope({
    required this.given,
    required this.data,
    required super.child,
  });

  // As the app gave it.
  final SpectrumThemeData given;

  // At its scale, or its stronger form.
  final SpectrumThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SpectrumTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_SpectrumScope old) =>
      !identical(data, old.data) && data != old.data;
}
