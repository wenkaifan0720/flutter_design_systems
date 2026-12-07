// The state sheet: every control in each of its states (rest, hover, the
// keyboard's focus, press, selected, selected with focus, off and wrong),
// held there, side by side. No state adds a ring; focus is the corner pips.
import 'package:cyberdeck_ui/cyberdeck_parts.dart' show CyberdeckTabSurface;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The state sheet page.
Widget kitStatesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'State sheet',
  wide: true,
  sections: const [StateSheet()],
);

/// The columns of the sheet.
const stateColumns = [
  'Rest',
  'Hover',
  'Focus',
  'Press',
  'Selected',
  'Selected + focus',
  'Disabled',
  'Error',
];

const _hover = {WidgetState.hovered};
const _focus = {WidgetState.focused};
const _press = {WidgetState.pressed};

/// Every control in every state it has, a row a control.
class StateSheet extends StatelessWidget {
  /// The sheet.
  const StateSheet({super.key});

  static void _none() {}

  @override
  Widget build(BuildContext context) {
    final theme = context.cyberdeckTheme;
    Widget held(
      Set<WidgetState> s,
      Widget Function(WidgetStatesController) b,
    ) => KitHeld(states: s, builder: (context, c) => b(c));
    Widget button(bool primary, Set<WidgetState> s, {bool off = false}) => held(
      s,
      (c) => primary
          ? CyberdeckButton.primary(
              onPressed: off ? null : _none,
              statesController: c,
              child: const Text('Save'),
            )
          : CyberdeckButton(
              onPressed: off ? null : _none,
              statesController: c,
              child: const Text('Cancel'),
            ),
    );
    Widget field(Set<WidgetState> s, {bool off = false, bool wrong = false}) =>
        SizedBox(
          width: 136,
          child: held(
            s,
            (c) => _Typed(
              (words) => CyberdeckTextField(
                statesController: c,
                enabled: !off,
                errorText: wrong ? '' : null,
                controller: words,
              ),
            ),
          ),
        );
    Widget check(
      Set<WidgetState> s, {
      bool on = false,
      bool off = false,
      bool wrong = false,
    }) => held(
      s,
      (c) => CyberdeckCheckbox(
        value: on,
        isError: wrong,
        semanticLabel: 'Check',
        statesController: c,
        onChanged: off ? null : (_) {},
      ),
    );
    Widget toggle(Set<WidgetState> s, {bool on = false, bool off = false}) =>
        held(
          s,
          (c) => CyberdeckSwitch(
            value: on,
            semanticLabel: 'Switch',
            statesController: c,
            onChanged: off ? null : (_) {},
          ),
        );
    Widget radio(Set<WidgetState> s, {bool on = false, bool off = false}) =>
        held(
          s,
          (c) => CyberdeckRadio<int>(
            value: 1,
            groupValue: on ? 1 : 0,
            semanticLabel: 'Radio',
            statesController: c,
            onChanged: off ? null : (_) {},
          ),
        );
    Widget chip(Set<WidgetState> s, {bool on = false, bool off = false}) =>
        held(
          s,
          (c) => CyberdeckChip(
            label: const Text('Fiction'),
            selected: on,
            statesController: c,
            onSelected: off ? null : (_) {},
          ),
        );
    Widget tab(Set<WidgetState> s, {bool on = false}) =>
        CyberdeckTabSurface(label: Text('Activity'), states: s, selected: on);
    const gap = SizedBox.shrink();
    final rows = <(String, List<Widget>)>[
      (
        'Button',
        [
          button(false, {}),
          button(false, _hover),
          button(false, _focus),
          button(false, _press),
          gap,
          gap,
          button(false, {}, off: true),
          gap,
        ],
      ),
      (
        'Primary',
        [
          button(true, {}),
          button(true, _hover),
          button(true, _focus),
          button(true, _press),
          gap,
          gap,
          button(true, {}, off: true),
          gap,
        ],
      ),
      (
        'Text field',
        [
          field({}),
          field(_hover),
          field(_focus),
          gap,
          gap,
          gap,
          field({}, off: true),
          field({}, wrong: true),
        ],
      ),
      (
        'Checkbox',
        [
          check({}),
          check(_hover),
          check(_focus),
          check(_press),
          check({}, on: true),
          check(_focus, on: true),
          check({}, off: true),
          check({}, wrong: true),
        ],
      ),
      (
        'Switch',
        [
          toggle({}),
          toggle(_hover),
          toggle(_focus),
          toggle(_press),
          toggle({}, on: true),
          toggle(_focus, on: true),
          toggle({}, off: true),
          gap,
        ],
      ),
      (
        'Radio',
        [
          radio({}),
          radio(_hover),
          radio(_focus),
          radio(_press),
          radio({}, on: true),
          radio(_focus, on: true),
          radio({}, off: true),
          gap,
        ],
      ),
      (
        'Chip',
        [
          chip({}),
          chip(_hover),
          chip(_focus),
          chip(_press),
          chip({}, on: true),
          chip(_focus, on: true),
          chip({}, off: true),
          gap,
        ],
      ),
      (
        'Tab',
        [
          tab({}),
          tab(_hover),
          tab(_focus),
          tab(_press),
          tab({}, on: true),
          tab(_focus, on: true),
          gap,
          gap,
        ],
      ),
    ];
    const cell = 152.0;
    const head = 96.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const FixedColumnWidth(cell),
        columnWidths: const {0: FixedColumnWidth(head)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              const SizedBox.shrink(),
              for (final name in stateColumns)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    name.toUpperCase(),
                    style: theme.textTheme.caption,
                  ),
                ),
            ],
          ),
          for (final (name, cells) in rows)
            TableRow(
              children: [
                Text(name.toUpperCase(), style: theme.textTheme.caption),
                // Each cell is a picture of a state, held: no pointer,
                // focus or screen reader reaches it, so it stays the state
                // its column names.
                for (final c in cells)
                  SizedBox(
                    height: 72,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ExcludeFocus(
                        child: IgnorePointer(child: ExcludeSemantics(child: c)),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// A field's words, held for a cell.
class _Typed extends StatefulWidget {
  const _Typed(this.builder);

  final Widget Function(TextEditingController words) builder;

  @override
  State<_Typed> createState() => _TypedState();
}

class _TypedState extends State<_Typed> {
  final _words = TextEditingController(text: 'Le Guin');

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_words);
}
