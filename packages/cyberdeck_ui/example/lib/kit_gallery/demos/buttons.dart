// Buttons: the filled main action, the outlined one, words alone, the
// danger block, and the square icon buttons.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The buttons page.
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: [
    KitSection(
      title: 'Kinds',
      note: 'One filled action per screen; the rest outlined or words.',
      children: [
        KitRow(
          children: [
            CyberdeckButton.primary(
              onPressed: () {},
              child: const Text('Save book'),
            ),
            CyberdeckButton(onPressed: () {}, child: const Text('Cancel')),
            CyberdeckButton.text(
              onPressed: () {},
              child: const Text('Details'),
            ),
          ],
        ),
        KitRow(
          children: [
            CyberdeckButton.primary(
              onPressed: () {},
              icon: const Icon(LucideIcons.plus),
              child: const Text('Add book'),
            ),
            CyberdeckButton(
              onPressed: () {},
              icon: const Icon(LucideIcons.share2),
              child: const Text('Share'),
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Destructive',
      children: [
        KitRow(
          children: [
            CyberdeckButton.primary(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Delete'),
            ),
            CyberdeckButton(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Clear shelf'),
            ),
            CyberdeckButton.text(
              isDestructiveAction: true,
              onPressed: () {},
              child: const Text('Remove'),
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Off',
      children: [
        KitRow(
          children: [
            const CyberdeckButton.primary(onPressed: null, child: Text('Save')),
            const CyberdeckButton(onPressed: null, child: Text('Cancel')),
            const CyberdeckButton.text(onPressed: null, child: Text('Details')),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Icon buttons',
      children: [
        KitRow(
          children: [
            CyberdeckIconButton(
              icon: const Icon(LucideIcons.search),
              semanticLabel: 'Search',
              onPressed: () {},
            ),
            CyberdeckIconButton(
              icon: const Icon(LucideIcons.bookmark),
              semanticLabel: 'Bookmark',
              isSelected: true,
              onPressed: () {},
            ),
            CyberdeckIconButton(
              icon: const Icon(LucideIcons.slidersHorizontal),
              semanticLabel: 'Filter',
              outlined: true,
              onPressed: () {},
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Toolbar',
      note:
          'One Tab stop; the arrows move along it. A toggle stays inverted '
          'while on.',
      children: [_Toolbar()],
    ),
  ],
);

class _Toolbar extends StatefulWidget {
  const _Toolbar();

  @override
  State<_Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends State<_Toolbar> {
  final on = <String>{'Bold'};

  @override
  Widget build(BuildContext context) => CyberdeckButtonGroup(
    semanticLabel: 'Text formatting',
    framed: true,
    children: [
      for (final (name, glyph) in const [
        ('Bold', LucideIcons.bold),
        ('Italic', LucideIcons.italic),
        ('Underline', LucideIcons.underline),
      ])
        CyberdeckIconButton(
          icon: Icon(glyph),
          semanticLabel: name,
          isSelected: on.contains(name),
          onPressed: () => setState(
            () => on.contains(name) ? on.remove(name) : on.add(name),
          ),
        ),
      CyberdeckButton.text(
        onPressed: () => setState(on.clear),
        child: const Text('Clear formatting'),
      ),
    ],
  );
}
