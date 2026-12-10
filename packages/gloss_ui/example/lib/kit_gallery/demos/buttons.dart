/// Gloss's keys: gel, pearl, letterpressed words, and beads.
library;

import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The buttons page.
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: [
    KitSection(
      title: 'Keys',
      note: 'One gel key per screen; pearl for the rest.',
      children: [
        KitRow(
          children: [
            GlossButton.filled(
              child: const Text('Plan the week'),
              onPressed: () {},
            ),
            GlossButton(child: const Text('Shopping list'), onPressed: () {}),
          ],
        ),
        KitRow(
          children: [
            GlossButton.filled(
              icon: const Icon(LucideIcons.plus),
              onPressed: () {},
              child: const Text('Add to plan'),
            ),
            GlossButton(
              icon: const Icon(LucideIcons.share2),
              onPressed: () {},
              child: const Text('Share'),
            ),
          ],
        ),
        KitRow(
          children: [
            GlossButton.text(child: const Text('Skip'), onPressed: () {}),
            GlossButton.text(
              icon: const Icon(LucideIcons.printer),
              onPressed: () {},
              child: const Text('Print'),
            ),
          ],
        ),
        const KitRow(
          children: [
            GlossButton.filled(onPressed: null, child: Text('Send the list')),
            GlossButton(onPressed: null, child: Text('Share')),
            GlossButton.text(onPressed: null, child: Text('Undo')),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Destructive',
      children: [
        KitRow(
          children: [
            GlossButton.filled(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Delete plan'),
            ),
            GlossButton(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Remove'),
            ),
            GlossButton.text(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Sign out'),
            ),
          ],
        ),
      ],
    ),
    const KitSection(title: 'Beads', children: [_Beads()]),
    const KitSection(
      title: 'Groups, toggles and the split key',
      children: [_Groups()],
    ),
  ],
);

class _Beads extends StatefulWidget {
  const _Beads();

  @override
  State<_Beads> createState() => _BeadsState();
}

class _BeadsState extends State<_Beads> {
  bool _saved = true;

  @override
  Widget build(BuildContext context) => KitRow(
    children: [
      GlossIconButton(
        onPressed: () => setState(() => _saved = !_saved),
        isSelected: _saved,
        tooltip: 'Save',
        icon: const Icon(LucideIcons.heart),
      ),
      GlossIconButton(
        onPressed: () {},
        tooltip: 'Timer',
        icon: const Icon(LucideIcons.timer),
      ),
      GlossIconButton.filled(
        onPressed: () {},
        tooltip: 'Add',
        icon: const Icon(LucideIcons.plus),
      ),
      GlossIconButton.plain(
        onPressed: () {},
        tooltip: 'Search',
        icon: const Icon(LucideIcons.search),
      ),
      const GlossIconButton(
        onPressed: null,
        tooltip: 'Reminders',
        icon: Icon(LucideIcons.bell),
      ),
    ],
  );
}

class _Groups extends StatefulWidget {
  const _Groups();

  @override
  State<_Groups> createState() => _GroupsState();
}

class _GroupsState extends State<_Groups> {
  Set<String> _diet = {'veg'};
  String _said = '';
  final Set<String> _marks = {'Bold'};

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      GlossButtonGroup(
        items: [
          GlossButtonGroupItem(
            label: const Text('Halve'),
            onPressed: () => setState(() => _said = 'Halved'),
          ),
          GlossButtonGroupItem(
            label: const Text('Double'),
            onPressed: () => setState(() => _said = 'Doubled'),
          ),
          GlossButtonGroupItem(
            label: const Text('Reset'),
            onPressed: () => setState(() => _said = ''),
          ),
        ],
      ),
      const SizedBox(height: GlossSpacing.regular),
      // A toolbar: one Tab stop, arrows between the keys; a latched key
      // stays sunk into the trough.
      GlossButtonGroup(
        semanticLabel: 'Text formatting',
        iconsOnly: true,
        items: [
          for (final (name, glyph) in const [
            ('Bold', LucideIcons.bold),
            ('Italic', LucideIcons.italic),
            ('Underline', LucideIcons.underline),
          ])
            GlossButtonGroupItem(
              label: Text(name),
              icon: Icon(glyph),
              selected: _marks.contains(name),
              onPressed: () => setState(
                () => _marks.contains(name)
                    ? _marks.remove(name)
                    : _marks.add(name),
              ),
            ),
        ],
      ),
      const SizedBox(height: GlossSpacing.regular),
      GlossToggleGroup<String>(
        semanticLabel: 'Diet',
        toggles: const [
          GlossToggle(value: 'veg', label: Text('Vegan')),
          GlossToggle(value: 'gf', label: Text('Gluten-free')),
          GlossToggle(value: 'df', label: Text('Dairy-free')),
        ],
        selected: _diet,
        onSelectionChanged: (next) => setState(() => _diet = next),
      ),
      const SizedBox(height: GlossSpacing.regular),
      Wrap(
        spacing: GlossSpacing.medium,
        runSpacing: GlossSpacing.medium,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          GlossSplitButton.filled(
            label: const Text('Add to plan'),
            onPressed: () => setState(() => _said = 'Added to tonight'),
            actions: [
              GlossSplitAction(
                label: 'Add to Friday',
                onPressed: () => setState(() => _said = 'Added to Friday'),
              ),
              GlossSplitAction(
                label: 'Add to the weekend',
                onPressed: () => setState(() => _said = 'Added to Saturday'),
              ),
            ],
          ),
          GlossSplitButton(
            label: const Text('Share'),
            onPressed: () {},
            actions: [GlossSplitAction(label: 'Copy link', onPressed: () {})],
          ),
          GlossLink(const Text('Read the method'), onPressed: () {}),
          const GlossKbd('Ctrl K'),
        ],
      ),
      if (_said.isNotEmpty) ...[
        const SizedBox(height: GlossSpacing.small),
        Text(_said, style: GlossTheme.of(context).textTheme.secondary),
      ],
    ],
  );
}
