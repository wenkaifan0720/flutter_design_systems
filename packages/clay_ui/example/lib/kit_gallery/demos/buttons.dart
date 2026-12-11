/// Clay's keys: the coral key, white clay keys, words alone, balls, groups,
/// toggles, split keys, links and key caps.
library;

import 'package:clay_ui/clay_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The buttons page.
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: [
    KitSection(
      title: 'Keys',
      note:
          'One coral key per screen; white clay for the rest; words alone '
          'for the least.',
      children: [
        KitRow(
          children: [
            ClayButton.filled(onPressed: () {}, child: Text('Add habit')),
            ClayButton(onPressed: () {}, child: Text('Log water')),
            ClayButton.text(onPressed: () {}, child: Text('Skip today')),
          ],
        ),
        KitRow(
          children: [
            ClayButton.filled(
              icon: const Icon(LucideIcons.plus),
              onPressed: () {},
              child: Text('New habit'),
            ),
            ClayButton(
              icon: const Icon(LucideIcons.share2),
              onPressed: () {},
              child: Text('Share week'),
            ),
            ClayButton.text(
              icon: const Icon(LucideIcons.download),
              onPressed: () {},
              child: Text('Export'),
            ),
          ],
        ),
        const KitRow(
          children: [
            ClayButton.filled(onPressed: null, child: Text('Save habit')),
            ClayButton(onPressed: null, child: Text('Pause')),
            ClayButton.text(onPressed: null, child: Text('Undo')),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Destructive',
      children: [
        KitRow(
          children: [
            ClayButton.filled(
              isDestructiveAction: true,
              onPressed: () {},
              child: Text('Delete habit'),
            ),
            ClayButton(
              isDestructiveAction: true,
              onPressed: () {},
              child: Text('Reset streak'),
            ),
            ClayButton.text(
              isDestructiveAction: true,
              onPressed: () {},
              child: Text('Sign out'),
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Balls',
      note:
          'A glyph on a round ball of clay; a toggle held on warms toward '
          'the accent; a bare glyph on a bar.',
      children: [
        KitRow(
          children: [
            ClayIconButton(
              onPressed: () {},
              icon: const Icon(LucideIcons.pencil),
              tooltip: 'Edit',
            ),
            ClayIconButton.filled(
              onPressed: () {},
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Add habit',
            ),
            const _Toggle(),
            ClayIconButton.plain(
              onPressed: () {},
              icon: const Icon(LucideIcons.search),
              tooltip: 'Search',
            ),
            const ClayIconButton(
              onPressed: null,
              icon: Icon(LucideIcons.trash2),
              tooltip: 'Delete',
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'A key face on its own',
      note: 'The face a dialog draws its keys with.',
      children: [
        const KitRow(
          children: [
            ClayButtonSurface(
              states: {WidgetState.pressed},
              kind: ClayButtonKind.filled,
              child: Text('Pressed'),
            ),
            ClayButtonSurface(
              states: {WidgetState.focused},
              child: Text('Focused'),
            ),
          ],
        ),
        ClayPressDepth(
          pressed: false,
          builder: (depth) => const SizedBox.shrink(),
        ),
      ],
    ),
    const KitSection(
      title: 'Groups, toggles and split keys',
      note:
          'Keys sharing one slab, a groove between them; toggles held on '
          'rise in the groove; a key with its other ways behind a ball.',
      children: [_Groups()],
    ),
    const KitSection(
      title: 'Links and keys on the keyboard',
      note: 'Words in coral ink, underlined under focus; a key cap in clay.',
      children: [_Links()],
    ),
  ],
);

class _Toggle extends StatefulWidget {
  const _Toggle();

  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  bool _on = true;

  @override
  Widget build(BuildContext context) => ClayIconButton(
    onPressed: () => setState(() => _on = !_on),
    isSelected: _on,
    icon: const Icon(LucideIcons.bell),
    tooltip: 'Reminders',
  );
}

class _Groups extends StatelessWidget {
  const _Groups();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClayButtonGroup(
        items: [
          ClayButtonGroupItem(
            label: Text('Skip'),
            icon: const Icon(LucideIcons.skipForward),
            onPressed: () {},
          ),
          ClayButtonGroupItem(
            label: Text('Snooze'),
            icon: const Icon(LucideIcons.alarmClock),
            onPressed: () {},
          ),
          ClayButtonGroupItem(
            label: Text('Note'),
            icon: const Icon(LucideIcons.notebookPen),
            onPressed: () {},
          ),
        ],
      ),
      const SizedBox(height: ClaySpacing.regular),
      // A toolbar: one Tab stop, arrows between the keys; a latched key
      // stays pressed into the slab.
      KitLive<Set<String>>(
        const {'bold'},
        (context, on, set) => ClayButtonGroup(
          semanticLabel: 'Text formatting',
          iconsOnly: true,
          items: [
            for (final (key, name, glyph) in const [
              ('bold', 'Bold', LucideIcons.bold),
              ('italic', 'Italic', LucideIcons.italic),
              ('underline', 'Underline', LucideIcons.underline),
            ])
              ClayButtonGroupItem(
                label: Text(name),
                icon: Icon(glyph),
                selected: on.contains(key),
                onPressed: () => set(
                  on.contains(key) ? ({...on}..remove(key)) : {...on, key},
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: ClaySpacing.regular),
      KitLive<Set<String>>(
        const {'morning'},
        (context, on, set) => ClayToggleGroup<String>(
          toggles: const [
            ClayToggle(value: 'morning', label: Text('Morning')),
            ClayToggle(value: 'afternoon', label: Text('Afternoon')),
            ClayToggle(value: 'evening', label: Text('Evening')),
          ],
          selected: on,
          onSelectionChanged: set,
        ),
      ),
      const SizedBox(height: ClaySpacing.regular),
      ClaySplitButton(
        label: Text('Log it'),
        onPressed: () => showClayToast(context, 'Logged for today'),
        actions: [
          ClaySplitAction(
            label: 'Log for yesterday',
            onPressed: () => showClayToast(context, 'Logged for yesterday'),
          ),
          ClaySplitAction(label: 'Log twice', onPressed: () {}),
        ],
      ),
    ],
  );
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) => KitRow(
    children: [
      ClayLink(Text('See all habits'), onPressed: () {}),
      const ClayLink(Text('Archived'), onPressed: null),
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [ClayKbd('Ctrl'), SizedBox(width: 4), ClayKbd('K')],
      ),
    ],
  );
}
