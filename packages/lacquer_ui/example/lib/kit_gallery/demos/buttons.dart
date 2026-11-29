/// Lacquer's buttons: brass, lacquer and words in brass; the inlaid focus
/// lines show under the keyboard alone.
library;

import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The buttons page.
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: [
    KitSection(
      title: 'Kinds',
      note: 'One brass button per screen; lacquer for the rest; brass words for the least.',
      children: [
        KitRow(
          children: [
            LacquerButton.primary(
              onPressed: () {},
              child: const Text('Save book'),
            ),
            LacquerButton(onPressed: () {}, child: const Text('Notes')),
            LacquerButton.text(onPressed: () {}, child: const Text('Skip')),
          ],
        ),
        KitRow(
          children: [
            LacquerButton.primary(
              icon: const Icon(LucideIcons.plus),
              onPressed: () {},
              child: const Text('Add a book'),
            ),
            LacquerButton(
              icon: const Icon(LucideIcons.share2),
              onPressed: () {},
              child: const Text('Share'),
            ),
            LacquerButton.text(
              icon: const Icon(LucideIcons.download),
              onPressed: () {},
              child: const Text('Export'),
            ),
          ],
        ),
        const KitRow(
          children: [
            LacquerButton.primary(onPressed: null, child: Text('Save book')),
            LacquerButton(onPressed: null, child: Text('Notes')),
            LacquerButton.text(onPressed: null, child: Text('Skip')),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Destructive',
      children: [
        KitRow(
          children: [
            LacquerButton.primary(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Remove'),
            ),
            LacquerButton(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Clear notes'),
            ),
            LacquerButton.text(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Sign out'),
            ),
          ],
        ),
      ],
    ),
    const KitSection(title: 'Icon buttons', children: [_Icons()]),
  ],
);

class _Icons extends StatefulWidget {
  const _Icons();

  @override
  State<_Icons> createState() => _IconsState();
}

class _IconsState extends State<_Icons> {
  bool _kept = true;

  @override
  Widget build(BuildContext context) => KitRow(
    children: [
      LacquerIconButton(
        icon: const Icon(LucideIcons.search),
        semanticLabel: 'Search',
        onPressed: () {},
      ),
      LacquerIconButton(
        icon: const Icon(LucideIcons.bookmark),
        semanticLabel: 'Keep',
        selected: _kept,
        onPressed: () => setState(() => _kept = !_kept),
      ),
      LacquerIconButton(
        icon: const Icon(LucideIcons.trash2),
        semanticLabel: 'Remove',
        onPressed: () {},
      ),
      const LacquerIconButton(
        icon: Icon(LucideIcons.share2),
        semanticLabel: 'Share',
        onPressed: null,
      ),
    ],
  );
}
