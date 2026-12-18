// The action parts: keys joined in a row, toggles, the segmented well, the
// split key, the link, key caps and the toolbar.
import 'package:pixel_art_ui/pixel_art_ui.dart';

import '../held.dart';
import 'sheet_kit.dart';

void _none() {}

const _marks = [
  PixelToggleOption(value: 'b', label: 'Bold'),
  PixelToggleOption(value: 'i', label: 'Italic'),
  PixelToggleOption(value: 'u', label: 'Under'),
];

const _views = [
  PixelToggleOption(
    value: 'list',
    label: 'List',
    icon: PixelIcon(PixelIcons.list),
  ),
  PixelToggleOption(
    value: 'chart',
    label: 'Chart',
    icon: PixelIcon(PixelIcons.chart),
  ),
  PixelToggleOption(
    value: 'tasks',
    label: 'Tasks',
    icon: PixelIcon(PixelIcons.tasks),
  ),
];

const _spans = [
  PixelToggleOption(value: 'day', label: 'Day'),
  PixelToggleOption(value: 'week', label: 'Week'),
  PixelToggleOption(value: 'month', label: 'Month'),
];

/// The actions sheet.
class ActionsSheet extends StatelessWidget {
  /// The sheet.
  const ActionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    Widget heldGroup(Set<WidgetState> states, {bool off = false}) => Held(
      states: states,
      builder: (context, sc) => PixelButtonGroup(
        items: [
          PixelButtonGroupItem(label: 'Copy', onPressed: _none),
          PixelButtonGroupItem(
            label: 'Paste',
            onPressed: off ? null : _none,
            statesController: sc,
          ),
          PixelButtonGroupItem(label: 'Share', onPressed: _none),
        ],
      ),
    );
    Widget heldLink(Set<WidgetState> states, {bool off = false}) => Held(
      states: states,
      builder: (context, sc) => PixelLink(
        const Text('Open the guide'),
        onPressed: off ? null : _none,
        statesController: sc,
      ),
    );
    final splitActions = [
      PixelSplitAction(label: 'Save a copy', onPressed: _none),
      PixelSplitAction(label: 'Save as draft', onPressed: _none),
      const PixelSplitAction(label: 'Export', onPressed: null),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetTitle(
          'Actions',
          sub: 'Joined keys keep their stepped corners at the ends of the row.',
        ),
        SheetSection(
          'Button group',
          children: [
            Spec('Rest', heldGroup(const {})),
            Spec('Hover', heldGroup(const {WidgetState.hovered})),
            Spec('Focus', heldGroup(const {WidgetState.focused})),
            Spec('Press', heldGroup(const {WidgetState.pressed})),
            Spec('Disabled', heldGroup(const {}, off: true)),
            Spec(
              'Icons only',
              PixelButtonGroup(
                iconsOnly: true,
                items: [
                  PixelButtonGroupItem(
                    label: 'Edit',
                    icon: const PixelIcon(PixelIcons.edit),
                    onPressed: _none,
                  ),
                  PixelButtonGroupItem(
                    label: 'Save',
                    icon: const PixelIcon(PixelIcons.save),
                    onPressed: _none,
                  ),
                  PixelButtonGroupItem(
                    label: 'Delete',
                    icon: const PixelIcon(PixelIcons.trash),
                    onPressed: _none,
                  ),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Toggle group',
          children: [
            Spec(
              'Any number on',
              Live<Set<String>>(
                initial: const {'b', 'u'},
                builder: (context, value, set) => PixelToggleGroup<String>(
                  options: _marks,
                  selected: value,
                  onSelectionChanged: set,
                  semanticLabel: 'Marks',
                ),
              ),
            ),
            Spec(
              'One on, icons',
              Live<Set<String>>(
                initial: const {'chart'},
                builder: (context, value, set) => PixelToggleGroup<String>(
                  options: _views,
                  selected: value,
                  onSelectionChanged: set,
                  multiSelectionEnabled: false,
                  emptySelectionAllowed: false,
                  iconsOnly: true,
                  semanticLabel: 'View',
                ),
              ),
            ),
            const Spec(
              'Disabled',
              PixelToggleGroup<String>(
                options: _marks,
                selected: {'i'},
                onSelectionChanged: null,
              ),
            ),
          ],
        ),
        SheetSection(
          'Segmented',
          children: [
            Spec(
              'One of a few',
              Live<String>(
                initial: 'week',
                builder: (context, value, set) => PixelSegmentedButton<String>(
                  options: _spans,
                  value: value,
                  onChanged: set,
                  semanticLabel: 'Span',
                ),
              ),
            ),
            Spec(
              'Filling its width',
              width: 120,
              Live<String>(
                initial: 'day',
                builder: (context, value, set) => PixelSegmentedButton<String>(
                  options: _spans,
                  value: value,
                  onChanged: set,
                  expanded: true,
                ),
              ),
            ),
            const Spec(
              'Disabled',
              PixelSegmentedButton<String>(
                options: _spans,
                value: 'month',
                onChanged: null,
              ),
            ),
          ],
        ),
        SheetSection(
          'Split button',
          children: [
            Spec(
              'Secondary',
              PixelSplitButton(
                label: 'Save',
                onPressed: _none,
                actions: splitActions,
              ),
            ),
            Spec(
              'Primary',
              PixelSplitButton.primary(
                label: 'Publish',
                icon: const PixelIcon(PixelIcons.upload),
                onPressed: _none,
                actions: splitActions,
              ),
            ),
            Spec(
              'Main action off',
              PixelSplitButton(
                label: 'Save',
                onPressed: null,
                actions: splitActions,
              ),
            ),
          ],
        ),
        SheetSection(
          'Link',
          children: [
            Spec('Rest', heldLink(const {})),
            Spec('Hover', heldLink(const {WidgetState.hovered})),
            Spec('Focus', heldLink(const {WidgetState.focused})),
            Spec('Press', heldLink(const {WidgetState.pressed})),
            Spec('Disabled', heldLink(const {}, off: true)),
          ],
        ),
        const SheetSection(
          'Key caps',
          children: [
            Spec(
              'A shortcut',
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [PixelKbd('Ctrl'), PixelGapX(2), PixelKbd('K')],
              ),
            ),
            Spec('One key', PixelKbd('Esc')),
            Spec(
              'Three',
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PixelKbd('Shift'),
                  PixelGapX(2),
                  PixelKbd('Alt'),
                  PixelGapX(2),
                  PixelKbd('F5'),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Toolbar',
          children: [
            Spec(
              'One tab stop; the arrows move along it',
              Live<Set<String>>(
                initial: const {'b'},
                builder: (context, value, set) => PixelToolbar(
                  semanticLabel: 'Formatting',
                  children: [
                    PixelIconButton(
                      icon: const PixelIcon(PixelIcons.back),
                      semanticLabel: 'Undo',
                      onPressed: _none,
                    ),
                    PixelIconButton(
                      icon: const PixelIcon(PixelIcons.forward),
                      semanticLabel: 'Redo',
                      onPressed: null,
                    ),
                    const PixelToolbarDivider(),
                    PixelToggleGroup<String>(
                      options: _marks,
                      selected: value,
                      onSelectionChanged: set,
                      semanticLabel: 'Marks',
                    ),
                    const PixelToolbarDivider(),
                    PixelButton(onPressed: _none, child: const Text('Clear')),
                  ],
                ),
              ),
            ),
            Spec(
              'Too narrow: the last controls fold',
              width: 84,
              PixelToolbar(
                semanticLabel: 'Commands',
                overflowBuilder: (context, hidden) => PixelIconButton(
                  icon: const PixelIcon(PixelIcons.more),
                  semanticLabel: '${hidden.length} more',
                  onPressed: _none,
                ),
                children: [
                  for (final (icon, name) in const [
                    (PixelIcons.edit, 'Edit'),
                    (PixelIcons.save, 'Save'),
                    (PixelIcons.filter, 'Filter'),
                    (PixelIcons.flag, 'Flag'),
                    (PixelIcons.trash, 'Delete'),
                    (PixelIcons.settings, 'Settings'),
                  ])
                    PixelIconButton(
                      icon: PixelIcon(icon),
                      semanticLabel: name,
                      onPressed: _none,
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
