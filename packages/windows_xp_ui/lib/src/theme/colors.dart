import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// This package's colours, by what they are for.
///
/// A surface that runs from light to dark has one colour here, and the others
/// follow from it.
///
/// {@category Theme}
@immutable
class WinXpColors with Diagnosticable {
  /// Colours with every value given.
  const WinXpColors({
    required this.face,
    required this.text,
    required this.secondaryText,
    required this.disabledText,
    required this.error,
    required this.button,
    required this.buttonLine,
    required this.accent,
    required this.hover,
    required this.disabledButton,
    required this.disabledLine,
    required this.field,
    required this.fieldText,
    required this.fieldLine,
    required this.selection,
    required this.onSelection,
    required this.boxLine,
    required this.mark,
    required this.progress,
    required this.arrowButton,
    required this.arrow,
    required this.track,
    required this.page,
    required this.pageEnd,
    required this.pageLine,
    required this.tabLine,
    required this.group,
    required this.line,
    required this.heading,
    required this.link,
    required this.title,
    required this.onTitle,
    required this.inactiveTitle,
    required this.onInactiveTitle,
    required this.titleButton,
    required this.closeButton,
    required this.tooltip,
    required this.onTooltip,
    required this.sidebar,
    required this.sidebarEnd,
    required this.sidebarBox,
    required this.onSidebarBox,
    required this.rule,
    required this.taskbar,
    required this.startButton,
    required this.tray,
  });

  /// This package's own colours in light mode.
  const WinXpColors.light()
    : this(
        face: const Color(0xFFECE9D8),
        text: const Color(0xFF000000),
        secondaryText: const Color(0xFF4F5865),
        disabledText: const Color(0xFFA1A192),
        error: const Color(0xFFC01000),
        button: const Color(0xFFF4F4F0),
        buttonLine: const Color(0xFF003C74),
        accent: const Color(0xFFA2C0ED),
        hover: const Color(0xFFF8B330),
        disabledButton: const Color(0xFFF5F4EA),
        disabledLine: const Color(0xFFC9C7BA),
        field: const Color(0xFFFFFFFF),
        fieldText: const Color(0xFF000000),
        fieldLine: const Color(0xFF7F9DB9),
        selection: const Color(0xFF316AC5),
        onSelection: const Color(0xFFFFFFFF),
        boxLine: const Color(0xFF1C5180),
        mark: const Color(0xFF21A121),
        progress: const Color(0xFF2ED330),
        arrowButton: const Color(0xFFC6D5FC),
        arrow: const Color(0xFF4D6185),
        track: const Color(0xFFF3F1EC),
        page: const Color(0xFFFCFCFE),
        pageEnd: const Color(0xFFF4F3EE),
        pageLine: const Color(0xFF919B9C),
        tabLine: const Color(0xFF91A7B4),
        group: const Color(0xFFD0D0BF),
        line: const Color(0xFFACA899),
        heading: const Color(0xFF0046D5),
        link: const Color(0xFF0000FF),
        title: const Color(0xFF0055E5),
        onTitle: const Color(0xFFFFFFFF),
        inactiveTitle: const Color(0xFF7A96DF),
        onInactiveTitle: const Color(0xFFD8E4F8),
        titleButton: const Color(0xFF4172F4),
        closeButton: const Color(0xFFE35F3B),
        tooltip: const Color(0xFFFFFFE1),
        onTooltip: const Color(0xFF000000),
        sidebar: const Color(0xFF7BA2E7),
        sidebarEnd: const Color(0xFF6375D6),
        sidebarBox: const Color(0xFFD6DFF7),
        onSidebarBox: const Color(0xFF215DC6),
        rule: const Color(0xFF3D95FF),
        taskbar: const Color(0xFF245DDB),
        startButton: const Color(0xFF44A645),
        tray: const Color(0xFF1290E8),
      );

  /// This package's own colours in dark mode.
  const WinXpColors.dark()
    : this(
        face: const Color(0xFF23262E),
        text: const Color(0xFFECEEF4),
        secondaryText: const Color(0xFFB3BAC9),
        disabledText: const Color(0xFF7F8797),
        error: const Color(0xFFFF9486),
        button: const Color(0xFF434855),
        buttonLine: const Color(0xFF0C0F16),
        accent: const Color(0xFF5A7AC4),
        hover: const Color(0xFFF8B330),
        disabledButton: const Color(0xFF2A2E37),
        disabledLine: const Color(0xFF3A404C),
        field: const Color(0xFF181A21),
        fieldText: const Color(0xFFECEEF4),
        fieldLine: const Color(0xFF667DA5),
        selection: const Color(0xFF2F62B8),
        onSelection: const Color(0xFFFFFFFF),
        boxLine: const Color(0xFF7D9CC4),
        mark: const Color(0xFF62D862),
        progress: const Color(0xFF2FAE2F),
        arrowButton: const Color(0xFF45588A),
        arrow: const Color(0xFFDFE8FB),
        track: const Color(0xFF20242D),
        page: const Color(0xFF2D313B),
        pageEnd: const Color(0xFF262A33),
        pageLine: const Color(0xFF4C5464),
        tabLine: const Color(0xFF4C5464),
        group: const Color(0xFF454C5B),
        line: const Color(0xFF4C5464),
        heading: const Color(0xFF8AB4FF),
        link: const Color(0xFF9CC0FF),
        title: const Color(0xFF043B9C),
        onTitle: const Color(0xFFFFFFFF),
        inactiveTitle: const Color(0xFF374361),
        onInactiveTitle: const Color(0xFFAAB3C8),
        titleButton: const Color(0xFF3359BE),
        closeButton: const Color(0xFFB14A2E),
        tooltip: const Color(0xFF3B3A2A),
        onTooltip: const Color(0xFFF4F1DC),
        sidebar: const Color(0xFF26407A),
        sidebarEnd: const Color(0xFF1A2550),
        sidebarBox: const Color(0xFF1D2540),
        onSidebarBox: const Color(0xFFC4D6FF),
        rule: const Color(0xFF4F95F0),
        taskbar: const Color(0xFF1A3E90),
        startButton: const Color(0xFF2B6734),
        tray: const Color(0xFF0B5898),
      );

  /// Whether these are colours for dark mode: light text on a dark [face].
  bool get isDark => face.computeLuminance() < .18;

  /// The ground of windows and dialogs.
  final Color face;

  /// The text on [face], on a [page] and on a [button].
  final Color text;

  /// What is less important, such as a second line.
  final Color secondaryText;

  /// The text of something that is switched off.
  final Color disabledText;

  /// A text that says what is wrong.
  final Color error;

  /// The middle of a button. It is lighter above and darker below.
  final Color button;

  /// The line round a button.
  final Color buttonLine;

  /// The ring in the default button, and in one that has the focus. It is
  /// lighter above and darker below.
  final Color accent;

  /// What the pointer is over: the ring in a button, and the upper edge of a
  /// tab.
  final Color hover;

  /// A button that is switched off.
  final Color disabledButton;

  /// The line round something that is switched off.
  final Color disabledLine;

  /// The surface of fields and lists.
  final Color field;

  /// The text on [field].
  final Color fieldText;

  /// The line round a field.
  final Color fieldLine;

  /// The surface of what is chosen in a list or in a text.
  final Color selection;

  /// The text on [selection].
  final Color onSelection;

  /// The line round a checkbox and a radio button.
  final Color boxLine;

  /// The tick of a checkbox and the dot of a radio button.
  final Color mark;

  /// The blocks of a progress bar.
  final Color progress;

  /// The small buttons in a field, such as the one that opens a list. They
  /// are lighter at the top at the start side.
  final Color arrowButton;

  /// The arrows on [arrowButton].
  final Color arrow;

  /// The track of a scroll bar.
  final Color track;

  /// The page of a tab, at the top.
  final Color page;

  /// The page of a tab, at the foot.
  final Color pageEnd;

  /// The line round the page of a tab.
  final Color pageLine;

  /// The line round a tab that is not chosen.
  final Color tabLine;

  /// The line round a group of controls.
  final Color group;

  /// The line round a menu and between its groups, and the dotted lines of a tree.
  final Color line;

  /// The title of a group.
  final Color heading;

  /// A link, and a number behind an item of a tree.
  final Color link;

  /// The title bar of the window in front. It is lighter at the top and darker at
  /// its edges.
  final Color title;

  /// The text on [title].
  final Color onTitle;

  /// The title bar of a window behind another.
  final Color inactiveTitle;

  /// The text on [inactiveTitle].
  final Color onInactiveTitle;

  /// The buttons in a title bar.
  final Color titleButton;

  /// The button that closes a window.
  final Color closeButton;

  /// The surface of a tooltip.
  final Color tooltip;

  /// The text on [tooltip], and the line round it.
  final Color onTooltip;

  /// The ground of a [WinXpSidebar], at the top.
  final Color sidebar;

  /// The ground of a [WinXpSidebar], at the foot.
  final Color sidebarEnd;

  /// The boxes on that ground.
  final Color sidebarBox;

  /// The text on [sidebarBox].
  final Color onSidebarBox;

  /// The line below the title of a part of a page, which fades out.
  final Color rule;

  /// The bar at the foot of the screen, and the buttons of the windows on it.
  final Color taskbar;

  /// The button at the start of that bar.
  final Color startButton;

  /// The end of that bar, with the clock.
  final Color tray;

  /// A copy with the given colours replaced.
  WinXpColors copyWith({
    Color? face,
    Color? text,
    Color? secondaryText,
    Color? disabledText,
    Color? error,
    Color? button,
    Color? buttonLine,
    Color? accent,
    Color? hover,
    Color? disabledButton,
    Color? disabledLine,
    Color? field,
    Color? fieldText,
    Color? fieldLine,
    Color? selection,
    Color? onSelection,
    Color? boxLine,
    Color? mark,
    Color? progress,
    Color? arrowButton,
    Color? arrow,
    Color? track,
    Color? page,
    Color? pageEnd,
    Color? pageLine,
    Color? tabLine,
    Color? group,
    Color? line,
    Color? heading,
    Color? link,
    Color? title,
    Color? onTitle,
    Color? inactiveTitle,
    Color? onInactiveTitle,
    Color? titleButton,
    Color? closeButton,
    Color? tooltip,
    Color? onTooltip,
    Color? sidebar,
    Color? sidebarEnd,
    Color? sidebarBox,
    Color? onSidebarBox,
    Color? rule,
    Color? taskbar,
    Color? startButton,
    Color? tray,
  }) => WinXpColors(
    face: face ?? this.face,
    text: text ?? this.text,
    secondaryText: secondaryText ?? this.secondaryText,
    disabledText: disabledText ?? this.disabledText,
    error: error ?? this.error,
    button: button ?? this.button,
    buttonLine: buttonLine ?? this.buttonLine,
    accent: accent ?? this.accent,
    hover: hover ?? this.hover,
    disabledButton: disabledButton ?? this.disabledButton,
    disabledLine: disabledLine ?? this.disabledLine,
    field: field ?? this.field,
    fieldText: fieldText ?? this.fieldText,
    fieldLine: fieldLine ?? this.fieldLine,
    selection: selection ?? this.selection,
    onSelection: onSelection ?? this.onSelection,
    boxLine: boxLine ?? this.boxLine,
    mark: mark ?? this.mark,
    progress: progress ?? this.progress,
    arrowButton: arrowButton ?? this.arrowButton,
    arrow: arrow ?? this.arrow,
    track: track ?? this.track,
    page: page ?? this.page,
    pageEnd: pageEnd ?? this.pageEnd,
    pageLine: pageLine ?? this.pageLine,
    tabLine: tabLine ?? this.tabLine,
    group: group ?? this.group,
    line: line ?? this.line,
    heading: heading ?? this.heading,
    link: link ?? this.link,
    title: title ?? this.title,
    onTitle: onTitle ?? this.onTitle,
    inactiveTitle: inactiveTitle ?? this.inactiveTitle,
    onInactiveTitle: onInactiveTitle ?? this.onInactiveTitle,
    titleButton: titleButton ?? this.titleButton,
    closeButton: closeButton ?? this.closeButton,
    tooltip: tooltip ?? this.tooltip,
    onTooltip: onTooltip ?? this.onTooltip,
    sidebar: sidebar ?? this.sidebar,
    sidebarEnd: sidebarEnd ?? this.sidebarEnd,
    sidebarBox: sidebarBox ?? this.sidebarBox,
    onSidebarBox: onSidebarBox ?? this.onSidebarBox,
    rule: rule ?? this.rule,
    taskbar: taskbar ?? this.taskbar,
    startButton: startButton ?? this.startButton,
    tray: tray ?? this.tray,
  );

  /// The colours between [a] and [b].
  static WinXpColors lerp(WinXpColors a, WinXpColors b, double t) {
    if (identical(a, b)) return a;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return WinXpColors(
      face: mix(a.face, b.face),
      text: mix(a.text, b.text),
      secondaryText: mix(a.secondaryText, b.secondaryText),
      disabledText: mix(a.disabledText, b.disabledText),
      error: mix(a.error, b.error),
      button: mix(a.button, b.button),
      buttonLine: mix(a.buttonLine, b.buttonLine),
      accent: mix(a.accent, b.accent),
      hover: mix(a.hover, b.hover),
      disabledButton: mix(a.disabledButton, b.disabledButton),
      disabledLine: mix(a.disabledLine, b.disabledLine),
      field: mix(a.field, b.field),
      fieldText: mix(a.fieldText, b.fieldText),
      fieldLine: mix(a.fieldLine, b.fieldLine),
      selection: mix(a.selection, b.selection),
      onSelection: mix(a.onSelection, b.onSelection),
      boxLine: mix(a.boxLine, b.boxLine),
      mark: mix(a.mark, b.mark),
      progress: mix(a.progress, b.progress),
      arrowButton: mix(a.arrowButton, b.arrowButton),
      arrow: mix(a.arrow, b.arrow),
      track: mix(a.track, b.track),
      page: mix(a.page, b.page),
      pageEnd: mix(a.pageEnd, b.pageEnd),
      pageLine: mix(a.pageLine, b.pageLine),
      tabLine: mix(a.tabLine, b.tabLine),
      group: mix(a.group, b.group),
      line: mix(a.line, b.line),
      heading: mix(a.heading, b.heading),
      link: mix(a.link, b.link),
      title: mix(a.title, b.title),
      onTitle: mix(a.onTitle, b.onTitle),
      inactiveTitle: mix(a.inactiveTitle, b.inactiveTitle),
      onInactiveTitle: mix(a.onInactiveTitle, b.onInactiveTitle),
      titleButton: mix(a.titleButton, b.titleButton),
      closeButton: mix(a.closeButton, b.closeButton),
      tooltip: mix(a.tooltip, b.tooltip),
      onTooltip: mix(a.onTooltip, b.onTooltip),
      sidebar: mix(a.sidebar, b.sidebar),
      sidebarEnd: mix(a.sidebarEnd, b.sidebarEnd),
      sidebarBox: mix(a.sidebarBox, b.sidebarBox),
      onSidebarBox: mix(a.onSidebarBox, b.onSidebarBox),
      rule: mix(a.rule, b.rule),
      taskbar: mix(a.taskbar, b.taskbar),
      startButton: mix(a.startButton, b.startButton),
      tray: mix(a.tray, b.tray),
    );
  }

  List<Color> get _all => [
    face,
    text,
    secondaryText,
    disabledText,
    error,
    button,
    buttonLine,
    accent,
    hover,
    disabledButton,
    disabledLine,
    field,
    fieldText,
    fieldLine,
    selection,
    onSelection,
    boxLine,
    mark,
    progress,
    arrowButton,
    arrow,
    track,
    page,
    pageEnd,
    pageLine,
    tabLine,
    group,
    line,
    heading,
    link,
    title,
    onTitle,
    inactiveTitle,
    onInactiveTitle,
    titleButton,
    closeButton,
    tooltip,
    onTooltip,
    sidebar,
    sidebarEnd,
    sidebarBox,
    onSidebarBox,
    rule,
    taskbar,
    startButton,
    tray,
  ];

  @override
  bool operator ==(Object other) =>
      other is WinXpColors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('face', face))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('secondaryText', secondaryText))
      ..add(ColorProperty('disabledText', disabledText))
      ..add(ColorProperty('error', error))
      ..add(ColorProperty('button', button))
      ..add(ColorProperty('buttonLine', buttonLine))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('hover', hover))
      ..add(ColorProperty('disabledButton', disabledButton))
      ..add(ColorProperty('disabledLine', disabledLine))
      ..add(ColorProperty('field', field))
      ..add(ColorProperty('fieldText', fieldText))
      ..add(ColorProperty('fieldLine', fieldLine))
      ..add(ColorProperty('selection', selection))
      ..add(ColorProperty('onSelection', onSelection))
      ..add(ColorProperty('boxLine', boxLine))
      ..add(ColorProperty('mark', mark))
      ..add(ColorProperty('progress', progress))
      ..add(ColorProperty('arrowButton', arrowButton))
      ..add(ColorProperty('arrow', arrow))
      ..add(ColorProperty('track', track))
      ..add(ColorProperty('page', page))
      ..add(ColorProperty('pageEnd', pageEnd))
      ..add(ColorProperty('pageLine', pageLine))
      ..add(ColorProperty('tabLine', tabLine))
      ..add(ColorProperty('group', group))
      ..add(ColorProperty('line', line))
      ..add(ColorProperty('heading', heading))
      ..add(ColorProperty('link', link))
      ..add(ColorProperty('title', title))
      ..add(ColorProperty('onTitle', onTitle))
      ..add(ColorProperty('inactiveTitle', inactiveTitle))
      ..add(ColorProperty('onInactiveTitle', onInactiveTitle))
      ..add(ColorProperty('titleButton', titleButton))
      ..add(ColorProperty('closeButton', closeButton))
      ..add(ColorProperty('tooltip', tooltip))
      ..add(ColorProperty('onTooltip', onTooltip))
      ..add(ColorProperty('sidebar', sidebar))
      ..add(ColorProperty('sidebarEnd', sidebarEnd))
      ..add(ColorProperty('sidebarBox', sidebarBox))
      ..add(ColorProperty('onSidebarBox', onSidebarBox))
      ..add(ColorProperty('rule', rule))
      ..add(ColorProperty('taskbar', taskbar))
      ..add(ColorProperty('startButton', startButton))
      ..add(ColorProperty('tray', tray));
  }
}
