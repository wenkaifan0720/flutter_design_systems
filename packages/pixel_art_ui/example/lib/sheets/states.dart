// Every M1 part in each of its states, held there, side by side. Focus is
// the four corner brackets; no state adds a ring.
import 'package:pixel_art_ui/pixel_art_ui.dart';

import '../held.dart';

/// The columns of the sheet.
const stateColumns = [
  'Rest',
  'Hover',
  'Focus',
  'Press',
  'Selected',
  'Disabled',
  'Error',
];

const _hover = {WidgetState.hovered};
const _focus = {WidgetState.focused};
const _press = {WidgetState.pressed};

/// The state sheet.
class StatesSheet extends StatelessWidget {
  /// The sheet.
  const StatesSheet({super.key});

  static void _none() {}

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final c = theme.colors;
    final cellW = grid.art(92);
    Widget held(
      Set<WidgetState> s,
      Widget Function(WidgetStatesController) b,
    ) => Held(states: s, builder: (context, c) => b(c));
    // One builder a row: (column index) -> specimen, null for none.
    Widget? button(int col, int kind) {
      if (col == 4 || col == 6) return null;
      final s = [
        <WidgetState>{},
        _hover,
        _focus,
        _press,
        <WidgetState>{},
        <WidgetState>{},
      ][col];
      final off = col == 5;
      return held(
        s,
        (sc) => switch (kind) {
          0 => PixelButton.primary(
            onPressed: off ? null : _none,
            statesController: sc,
            child: const Text('Save'),
          ),
          1 => PixelButton(
            onPressed: off ? null : _none,
            statesController: sc,
            child: const Text('Cancel'),
          ),
          _ => PixelButton.text(
            onPressed: off ? null : _none,
            statesController: sc,
            child: const Text('Undo'),
          ),
        },
      );
    }

    Set<WidgetState> st(int col) => switch (col) {
      1 => _hover,
      2 => _focus,
      3 => _press,
      _ => const {},
    };
    final rows = <(String, Widget? Function(int col))>[
      ('Button primary', (col) => button(col, 0)),
      ('Button secondary', (col) => button(col, 1)),
      ('Button quiet', (col) => button(col, 2)),
      (
        'Icon button',
        (col) => col == 6
            ? null
            : held(
                st(col),
                (sc) => PixelIconButton(
                  icon: const PixelIcon(PixelIcons.edit),
                  semanticLabel: 'Edit',
                  isSelected: col == 4 ? true : null,
                  onPressed: col == 5 ? null : _none,
                  statesController: sc,
                ),
              ),
      ),
      (
        'Text field',
        (col) => col == 3 || col == 4
            ? null
            : SizedBox(
                width: cellW - grid.art(8),
                child: held(
                  st(col),
                  (sc) => _Typed(
                    text: col == 6 ? '' : 'Studio map',
                    builder: (words) => PixelTextField(
                      controller: words,
                      statesController: sc,
                      semanticLabel: 'Title',
                      hintText: 'Add a title',
                      autofocus: col == 2,
                      enabled: col != 5,
                      errorText: col == 6 ? 'Enter a title' : null,
                    ),
                  ),
                ),
              ),
      ),
      (
        'Checkbox',
        (col) => held(
          st(col),
          (sc) => PixelCheckbox(
            value: col == 4,
            isError: col == 6,
            semanticLabel: 'Done',
            statesController: sc,
            onChanged: col == 5 ? null : (_) {},
          ),
        ),
      ),
      (
        'Radio',
        (col) => col == 6
            ? null
            : held(
                st(col),
                (sc) => PixelRadio<int>(
                  value: 1,
                  groupValue: col == 4 ? 1 : 0,
                  semanticLabel: 'Daily',
                  statesController: sc,
                  onChanged: col == 5 ? null : (_) {},
                ),
              ),
      ),
      (
        'Switch',
        (col) => col == 6
            ? null
            : held(
                st(col),
                (sc) => PixelSwitch(
                  value: col == 4,
                  semanticLabel: 'Alerts',
                  statesController: sc,
                  onChanged: col == 5 ? null : (_) {},
                ),
              ),
      ),
      (
        'Slider',
        (col) => col == 4 || col == 6
            ? null
            : SizedBox(
                width: cellW - grid.art(8),
                child: held(
                  st(col),
                  (sc) => PixelSlider(
                    value: 0.4,
                    semanticLabel: 'Goal',
                    statesController: sc,
                    onChanged: col == 5 ? null : (_) {},
                  ),
                ),
              ),
      ),
      (
        'Select',
        (col) => col == 3 || col == 4
            ? null
            : SizedBox(
                width: cellW - grid.art(8),
                child: held(
                  st(col),
                  (sc) => PixelSelect<String>(
                    items: const [
                      PixelSelectItem(value: 'open', label: 'Open studio'),
                      PixelSelectItem(value: 'guide', label: 'Field guide'),
                    ],
                    value: col == 6 ? null : 'guide',
                    hintText: 'Pick one',
                    errorText: col == 6 ? 'Pick a project' : null,
                    statesController: sc,
                    onChanged: col == 5 ? null : (_) {},
                  ),
                ),
              ),
      ),
      (
        'Tabs',
        (col) => col == 6
            ? null
            : held(
                st(col),
                (sc) => PixelTabBar(
                  tabs: [
                    PixelTab(label: const Text('Day'), statesController: sc),
                    const PixelTab(label: Text('Week')),
                  ],
                  selectedIndex: col == 4 ? 0 : 1,
                  onChanged: col == 5 ? null : (_) {},
                ),
              ),
      ),
      (
        'Chip',
        (col) => col == 6
            ? null
            : held(
                st(col),
                (sc) => PixelChip(
                  label: const Text('Studio'),
                  selected: col == 4,
                  enabled: col != 5,
                  statesController: sc,
                  onSelected: (_) {},
                ),
              ),
      ),
      (
        'Card',
        (col) => col == 6
            ? null
            : SizedBox(
                width: cellW - grid.art(8),
                child: held(
                  st(col),
                  (sc) => PixelCard(
                    selected: col == 4,
                    statesController: sc,
                    onTap: col == 5 ? null : _none,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PixelText(
                          'Field guide',
                          style: theme.textTheme.body.copyWith(color: c.text),
                        ),
                        PixelText(
                          '12 tasks',
                          style: theme.textTheme.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
      (
        'List row',
        (col) => col == 6
            ? null
            : SizedBox(
                width: cellW - grid.art(4),
                child: held(
                  st(col),
                  (sc) => PixelListTile(
                    leading: const PixelIcon(PixelIcons.folder),
                    title: const Text('Notes'),
                    subtitle: const Text('12 tasks'),
                    trailing: const PixelIcon(PixelIcons.chevronEnd),
                    selected: col == 4,
                    enabled: col != 5,
                    statesController: sc,
                    onTap: _none,
                  ),
                ),
              ),
      ),
    ];
    final cap = theme.textTheme.caption.copyWith(color: c.textMuted);
    Widget cell(Widget? child) => SizedBox(
      width: cellW,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: grid.art(4),
          vertical: grid.art(5),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child:
              child ??
              PixelText(
                '-',
                style: theme.textTheme.caption.copyWith(color: c.textFaint),
              ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetTitle(
          'Pixel · ${c.isDark ? 'night' : 'day'} · ${theme.effects.name}',
          sub: 'Every part in every state. Focus is the corner brackets, never a ring.',
        ),
        // The matrix is wider than a phone, and than a desk by a little: it
        // scrolls sideways.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(width: grid.art(60)),
                  for (final s in stateColumns)
                    SizedBox(
                      width: cellW,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: grid.art(4)),
                        child: PixelText(s.toUpperCase(), style: cap),
                      ),
                    ),
                ],
              ),
              for (final (name, build) in rows)
                Row(
                  children: [
                    SizedBox(
                      width: grid.art(60),
                      child: PixelText(
                        name,
                        style: theme.textTheme.label.copyWith(color: c.text),
                      ),
                    ),
                    for (var col = 0; col < stateColumns.length; col++)
                      cell(build(col)),
                  ],
                ),
            ],
          ),
        ),
        const PixelGapY(8),
        SheetTitle(
          'Feedback',
          sub: 'Progress at 0, 35% and done, running; the spinner; a toast and a dialog are their own captures.',
        ),
        Wrap(
          spacing: grid.art(8),
          runSpacing: grid.art(4),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final v in <double?>[0, 0.35, 1, null])
              SizedBox(
                width: grid.art(70),
                child: PixelProgressBar(value: v, semanticLabel: 'Upload'),
              ),
            const PixelSpinner(),
            const PixelAvatar(initials: 'MR', semanticLabel: 'Maya Reed'),
            const PixelAvatar(
              initials: 'SO',
              tone: 1,
              semanticLabel: 'Sam Okafor',
            ),
            const PixelAvatar(
              initials: 'NH',
              tone: 2,
              semanticLabel: 'Noor Haddad',
            ),
            const PixelAvatar(
              initials: 'IP',
              tone: 3,
              size: 16,
              semanticLabel: 'Inez Park',
            ),
          ],
        ),
      ],
    );
  }
}

class _Typed extends StatefulWidget {
  const _Typed({required this.text, required this.builder});
  final String text;
  final Widget Function(TextEditingController words) builder;

  @override
  State<_Typed> createState() => _TypedState();
}

class _TypedState extends State<_Typed> {
  late final TextEditingController _words = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_words);
}
