import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:windows_xp_ui/windows_xp_ui.dart';

/// A part in one of its states, as drawings.dart has it.
class DrawnPart {
  /// [build] in the middle of a picture of [size] pixels, on [ground].
  const DrawnPart(
    this.size,
    this.build, {
    this.states = const {},
    this.isHeld = false,
    this.ground = const Color(0xFFECE9D8),
    this.pointer,
  });

  /// The size of the picture, with four pixels round the part.
  final Size size;

  /// Builds the part in the states of [controller].
  final Widget Function(WidgetStatesController controller) build;

  /// The states it starts in.
  final Set<WidgetState> states;

  /// Whether the mouse holds it pressed.
  final bool isHeld;

  /// What lies under it.
  final Color ground;

  /// Where the mouse is once it has been pressed, in pixels of the picture.
  final Offset? pointer;
}

const _hovered = {WidgetState.hovered}, _focused = {WidgetState.focused};
const _page = Color(0xFFFCFCFE);

void _nothing([Object? _]) {}

DrawnPart _button({
  Set<WidgetState> states = const {},
  bool isHeld = false,
  bool isDefault = false,
  bool enabled = true,
}) => DrawnPart(
  const Size(81, 29),
  (controller) => WinXpButton(
    onPressed: enabled ? _nothing : null,
    isDefault: isDefault,
    statesController: controller,
    child: const Text('Open'),
  ),
  states: states,
  isHeld: isHeld,
);

DrawnPart _box(
  bool? value, {
  Set<WidgetState> states = const {},
  bool isHeld = false,
  bool enabled = true,
}) => DrawnPart(
  const Size(21, 21),
  (controller) => WinXpCheckbox(
    value: value,
    tristate: true,
    onChanged: enabled ? _nothing : null,
    statesController: controller,
    semanticLabel: 'Names',
  ),
  states: states,
  isHeld: isHeld,
  ground: _page,
);

DrawnPart _radio(
  int chosen, {
  Set<WidgetState> states = const {},
  bool isHeld = false,
  bool enabled = true,
}) => DrawnPart(
  const Size(21, 21),
  (controller) => WinXpRadio<int>(
    value: 1,
    groupValue: chosen,
    onChanged: enabled ? _nothing : null,
    statesController: controller,
    semanticLabel: 'Daily',
  ),
  states: states,
  isHeld: isHeld,
  ground: _page,
);

DrawnPart _select({Set<WidgetState> states = const {}, bool enabled = true}) =>
    DrawnPart(
      const Size(78, 29),
      (controller) => WinXpSelect<int>(
        items: const [WinXpSelectItem(value: 1, label: 'Week')],
        value: 1,
        onChanged: enabled ? _nothing : null,
        statesController: controller,
      ),
      states: states,
      ground: _page,
    );

DrawnPart _slider({bool enabled = true}) => DrawnPart(
  const Size(88, 36),
  (_) => WinXpSlider(
    value: .5,
    divisions: 4,
    onChanged: enabled ? _nothing : null,
    semanticLabel: 'Speed',
  ),
  ground: _page,
);

const _commands = [
  WinXpMenuEntry(
    label: '&View',
    children: [
      WinXpMenuEntry(label: '&Undo', shortcut: 'Ctrl+Z', onPressed: _nothing),
      WinXpMenuEntry(label: 'Cu&t', shortcut: 'Ctrl+X'),
      WinXpMenuEntry.divider(),
      WinXpMenuEntry(label: '&Names', checked: true, onPressed: _nothing),
      WinXpMenuEntry(
        label: '&List',
        checked: true,
        isRadio: true,
        onPressed: _nothing,
      ),
      WinXpMenuEntry(
        label: '&More',
        children: [WinXpMenuEntry(label: '&All', onPressed: _nothing)],
      ),
    ],
  ),
  WinXpMenuEntry(
    label: '&Edit',
    children: [WinXpMenuEntry(label: '&All', onPressed: _nothing)],
  ),
  WinXpMenuEntry(label: '&Help'),
];

DrawnPart _tool({
  Set<WidgetState> states = const {},
  bool isHeld = false,
  bool enabled = true,
  bool? isSelected,
}) => DrawnPart(
  const Size(68, 46),
  (controller) => WinXpToolbar(
    children: [
      WinXpToolButton(
        icon: const WinXpIcon(WinXpIcons.add),
        onPressed: enabled ? _nothing : null,
        isSelected: isSelected,
        statesController: controller,
        child: const Text('New'),
      ),
    ],
  ),
  states: states,
  isHeld: isHeld,
);

DrawnPart _scrollBar(Axis axis, {double content = 160}) => DrawnPart(
  axis == Axis.vertical ? const Size(66, 88) : const Size(88, 66),
  (_) => _Scrolled(axis, content),
  ground: _page,
);

class _Scrolled extends StatefulWidget {
  const _Scrolled(this.axis, this.content);

  final Axis axis;
  final double content;

  @override
  State<_Scrolled> createState() => _ScrolledState();
}

class _ScrolledState extends State<_Scrolled> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vertical = widget.axis == Axis.vertical;
    return WinXpScrollArea(
      controller: vertical ? _scroll : null,
      horizontalController: vertical ? null : _scroll,
      alwaysShown: true,
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: widget.axis,
        child: SizedBox.square(
          dimension: WinXpGrid.of(context).size(widget.content),
        ),
      ),
    );
  }
}

/// Every part in every state that drawings.dart has.
final Map<String, DrawnPart> parts = {
  'button': _button(),
  'button.default': _button(isDefault: true),
  'button.hovered': _button(states: _hovered),
  'button.pressed': _button(isHeld: true),
  'button.focused': _button(states: _focused),
  'button.off': _button(enabled: false),
  'checkbox': _box(false),
  'checkbox.checked': _box(true),
  'checkbox.mixed': _box(null),
  'checkbox.hovered': _box(true, states: _hovered),
  'checkbox.pressed': _box(true, isHeld: true),
  'checkbox.off': _box(true, enabled: false),
  'radio': _radio(0),
  'radio.chosen': _radio(1),
  'radio.hovered': _radio(1, states: _hovered),
  'radio.pressed': _radio(1, isHeld: true),
  'radio.off': _radio(1, enabled: false),
  'select': _select(),
  'select.focused': _select(states: _focused),
  'select.off': _select(enabled: false),
  'textField': DrawnPart(
    const Size(78, 29),
    (_) => const WinXpTextField(hintText: 'Name'),
    ground: _page,
  ),
  'textField.off': DrawnPart(
    const Size(78, 29),
    (_) => const WinXpTextField(hintText: 'Name', enabled: false),
    ground: _page,
  ),
  'numberField': DrawnPart(
    const Size(58, 29),
    (_) => const WinXpNumberField(value: 12, onChanged: _nothing),
    ground: _page,
  ),
  'slider': _slider(),
  'slider.off': _slider(enabled: false),
  'groupBox': DrawnPart(
    const Size(98, 48),
    (_) => const WinXpGroupBox(label: Text('When'), child: SizedBox.expand()),
    ground: _page,
  ),
  'tabs': DrawnPart(
    const Size(158, 68),
    (_) => const WinXpTabs(
      tabs: [
        WinXpTab(label: 'Day'),
        WinXpTab(label: 'Week'),
        WinXpTab(label: 'Month'),
      ],
      selectedIndex: 1,
      onChanged: _nothing,
      child: SizedBox.expand(),
    ),
  ),
  'menuBar': DrawnPart(
    const Size(148, 32),
    (_) => const WinXpMenuBar(menus: _commands),
  ),
  'menu': DrawnPart(
    const Size(148, 158),
    (_) => const Align(
      alignment: Alignment.topLeft,
      child: WinXpMenuBar(menus: _commands),
    ),
    isHeld: true,
    pointer: const Offset(60, 38),
  ),
  'toolButton': _tool(),
  'toolButton.hovered': _tool(states: _hovered),
  'toolButton.pressed': _tool(isHeld: true),
  'toolButton.chosen': _tool(isSelected: true),
  'toolButton.off': _tool(enabled: false),
  'scrollBar': _scrollBar(Axis.vertical),
  'scrollBar.horizontal': _scrollBar(Axis.horizontal),
  'scrollBar.off': _scrollBar(Axis.vertical, content: 20),
  'listBox': DrawnPart(
    const Size(88, 64),
    (_) => WinXpListBox<String>(
      items: const ['Regular', 'Bold', 'Light'],
      labelOf: (name) => name,
      selected: const {'Bold'},
      onSelected: _nothing,
    ),
    ground: _page,
  ),
  'table': DrawnPart(
    const Size(188, 78),
    (_) => WinXpTable<String>(
      columns: [
        WinXpTableColumn(label: 'Name', textOf: (name) => name, width: 90),
        WinXpTableColumn(
          label: 'Size',
          textOf: (name) => '${name.length} KB',
          width: 60,
          numeric: true,
        ),
      ],
      rows: const ['Index', 'Map'],
      selected: const {'Map'},
      onSelected: _nothing,
      sortColumnIndex: 0,
      onSort: (_, _) {},
      isChecked: (name) => name == 'Map',
      onChecked: (_, _) {},
    ),
    ground: _page,
  ),
  'tree': DrawnPart(
    const Size(128, 84),
    (_) => const _Folders(),
    ground: _page,
  ),
  'statusBar': DrawnPart(
    const Size(168, 31),
    (_) => const WinXpStatusBar(
      hasSizeGrip: true,
      panes: [
        WinXpStatusPane(Text('12 tasks')),
        WinXpStatusPane(Text('3 done'), width: 80),
      ],
    ),
  ),
  'progressBar': DrawnPart(
    const Size(108, 22),
    (_) => const WinXpProgressBar(value: .5, semanticLabel: 'Copying'),
  ),
  'progressBar.full': DrawnPart(
    const Size(108, 22),
    (_) => const WinXpProgressBar(value: 1, semanticLabel: 'Copying'),
  ),
  'window': _window(),
  'window.behind': _window(isActive: false),
  'dialog': DrawnPart(
    const Size(128, 88),
    (_) => const WinXpDialog(
      title: SizedBox(),
      onHelp: _nothing,
      child: SizedBox.shrink(),
    ),
  ),
  for (final (name, button) in const [
    ('minimize', WinXpTitleButton.minimize(onPressed: _nothing)),
    ('maximize', WinXpTitleButton.maximize(onPressed: _nothing)),
    ('restore', WinXpTitleButton.restore(onPressed: _nothing)),
    ('help', WinXpTitleButton.help(onPressed: _nothing)),
    ('close', WinXpTitleButton.close(onPressed: _nothing)),
    ('off', WinXpTitleButton.maximize(onPressed: null)),
  ]) ...{
    'titleButton.$name': _titleButton(button),
    if (name == 'close') 'titleButton.pressed': _titleButton(button, true),
  },
  'sidebar': DrawnPart(
    const Size(217, 128),
    (_) => const WinXpSidebar(
      children: [
        WinXpSidebarBox(
          title: Text('Tasks'),
          child: WinXpSidebarLink(
            onPressed: _nothing,
            child: Text('Add a task'),
          ),
        ),
        WinXpSidebarBox(
          title: Text('Details'),
          initiallyExpanded: false,
          child: SizedBox(),
        ),
      ],
    ),
  ),
  'sectionHeader': DrawnPart(
    const Size(318, 27),
    (_) => const WinXpSectionHeader(title: Text('This week')),
    ground: const Color(0xFFFFFFFF),
  ),
  'taskbar': DrawnPart(
    const Size(349, 38),
    (_) => const WinXpTaskbar(
      start: WinXpStartButton(
        onPressed: _nothing,
        semanticLabel: 'Start',
        icon: WinXpIcon(WinXpIcons.add),
        child: WinXpIcon(WinXpIcons.more),
      ),
      trailing: Text('10:58'),
      children: [
        WinXpTaskButton(
          isActive: true,
          onPressed: _nothing,
          child: Text('Notes'),
        ),
        WinXpTaskButton(onPressed: _nothing, child: Text('Tasks')),
      ],
    ),
  ),
  'textField.lines': DrawnPart(
    const Size(108, 60),
    (_) => const WinXpTextField(hintText: 'Notes', maxLines: 3),
    ground: _page,
  ),
};

// The titles and the word on the start button are smooth letters, which every
// system draws in its own way: they are left out.
DrawnPart _window({bool isActive = true}) => DrawnPart(
  const Size(168, 88),
  (_) => WinXpWindow(
    title: const SizedBox(),
    isActive: isActive,
    buttons: const [
      WinXpTitleButton.minimize(onPressed: _nothing),
      WinXpTitleButton.maximize(onPressed: _nothing),
      WinXpTitleButton.close(onPressed: _nothing),
    ],
    child: const SizedBox.expand(),
  ),
  ground: const Color(0xFF3A6EA5),
);

DrawnPart _titleButton(WinXpTitleButton button, [bool isHeld = false]) =>
    DrawnPart(
      const Size(29, 29),
      (_) => button,
      isHeld: isHeld,
      ground: const Color(0xFF0055E5),
    );

class _Folders extends StatefulWidget {
  const _Folders();

  @override
  State<_Folders> createState() => _FoldersState();
}

class _FoldersState extends State<_Folders> {
  final _folders = WinXpTreeController<String>(
    roots: const ['Mail', 'Notes'],
    childrenOf: (name) => name == 'Mail' ? const ['Inbox', 'Sent'] : const [],
    expanded: const ['Mail'],
    selected: const ['Inbox'],
  );

  @override
  void dispose() {
    _folders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WinXpTree<String>(
    controller: _folders,
    labelOf: (name) => name,
    onSelected: _nothing,
  );
}

final GlobalKey _picture = GlobalKey();

/// Draws [part] at [ratio] device pixels for a logical one.
Future<RenderRepaintBoundary> drawPart(
  WidgetTester tester,
  DrawnPart part,
  double ratio, {
  TextDirection textDirection = TextDirection.ltr,
}) async {
  final block = ratio.round();
  tester.view
    ..physicalSize = part.size * block.toDouble()
    ..devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
  final controller = WidgetStatesController(part.states);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MediaQuery.fromView(
      view: tester.view,
      child: WinXpTheme(
        data: WinXpThemeData.light(),
        child: Localizations(
          locale: const Locale('en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: textDirection,
            child: RepaintBoundary(
              key: _picture,
              child: ColoredBox(
                color: part.ground,
                child: FocusScope(
                  child: Overlay.wrap(
                    child: Padding(
                      padding: EdgeInsets.all(4 * block / ratio),
                      child: part.build(controller),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (part.isHeld) {
    final mouse = await tester.startGesture(
      tester.getCenter(
        find.byType(RawButton).evaluate().isEmpty
            ? find.byKey(_picture)
            : find.byType(RawButton).first,
      ),
      kind: PointerDeviceKind.mouse,
    );
    if (part.pointer case final pointer?) {
      await tester.pumpAndSettle();
      await mouse.moveTo(pointer * (block / ratio));
    }
    addTearDown(mouse.up);
  }
  await tester.pumpAndSettle();
  return _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
}
