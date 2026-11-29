import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// Keys: outlined, the main action, words alone, a loss to confirm, small
/// keys and glyph keys.
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: const [_Keys(), _Glyphs()],
);

class _Keys extends StatelessWidget {
  const _Keys();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Keys',
    note:
        'A pencil box round handwritten words. The main action is filled '
        'with the ink and drawn twice; a loss to confirm, in the danger ink.',
    children: [
      KitRow(
        children: [
          SketchButton(onPressed: () {}, child: const Text('Cancel')),
          SketchButton.primary(
            onPressed: () {},
            child: const Text('Save book'),
          ),
          SketchButton.text(onPressed: () {}, child: const Text('Details')),
        ],
      ),
      KitRow(
        children: [
          SketchButton(
            icon: const Icon(LucideIcons.share2),
            onPressed: () {},
            child: const Text('Share'),
          ),
          SketchButton(
            isDestructiveAction: true,
            onPressed: () {},
            child: const Text('Remove'),
          ),
          SketchButton.primary(
            isDestructiveAction: true,
            onPressed: () {},
            child: const Text('Remove book'),
          ),
        ],
      ),
      KitRow(
        children: [
          SketchButton(
            small: true,
            onPressed: () {},
            child: const Text('Small'),
          ),
          SketchButton.primary(
            small: true,
            onPressed: () {},
            child: const Text('Small main'),
          ),
        ],
      ),
      const KitRow(
        children: [
          SketchButton(onPressed: null, child: Text('Disabled')),
          SketchButton.primary(onPressed: null, child: Text('Disabled')),
          SketchButton.text(onPressed: null, child: Text('Disabled')),
        ],
      ),
    ],
  );
}

class _Glyphs extends StatefulWidget {
  const _Glyphs();

  @override
  State<_Glyphs> createState() => _GlyphsState();
}

class _GlyphsState extends State<_Glyphs> {
  bool _starred = true;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Glyph keys',
    note: 'No line at rest; a loop in the ink round one held down.',
    children: [
      KitRow(
        children: [
          SketchIconButton(
            icon: const Icon(LucideIcons.search),
            semanticLabel: 'Search',
            onPressed: () {},
          ),
          SketchIconButton(
            icon: const Icon(LucideIcons.arrowUpDown),
            semanticLabel: 'Sort',
            onPressed: () {},
          ),
          SketchIconButton(
            icon: const Icon(LucideIcons.star),
            semanticLabel: 'Starred',
            selected: _starred,
            onPressed: () => setState(() => _starred = !_starred),
          ),
          const SketchIconButton(
            icon: Icon(LucideIcons.trash2),
            semanticLabel: 'Delete',
            onPressed: null,
          ),
        ],
      ),
    ],
  );
}
