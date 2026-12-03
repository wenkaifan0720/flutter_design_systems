import 'package:carbon_ui/carbon_ui.dart';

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
        "Carbon's button kinds: primary (one per screen), secondary, "
        'tertiary and ghost, the label at the start and the icon at the end; '
        'danger for a loss to confirm.',
    children: [
      KitRow(
        children: [
          CarbonButton(onPressed: () {}, child: const Text('Cancel')),
          CarbonButton.primary(
            onPressed: () {},
            child: const Text('Save book'),
          ),
          CarbonButton.text(onPressed: () {}, child: const Text('Details')),
        ],
      ),
      KitRow(
        children: [
          CarbonButton(
            icon: const CarbonIcon(CarbonIcons.share),
            onPressed: () {},
            child: const Text('Share'),
          ),
          CarbonButton(
            isDestructiveAction: true,
            onPressed: () {},
            child: const Text('Remove'),
          ),
          CarbonButton.primary(
            isDestructiveAction: true,
            onPressed: () {},
            child: const Text('Remove book'),
          ),
        ],
      ),
      KitRow(
        children: [
          CarbonButton(
            small: true,
            onPressed: () {},
            child: const Text('Small'),
          ),
          CarbonButton.primary(
            small: true,
            onPressed: () {},
            child: const Text('Small main'),
          ),
        ],
      ),
      const KitRow(
        children: [
          CarbonButton(onPressed: null, child: Text('Disabled')),
          CarbonButton.primary(onPressed: null, child: Text('Disabled')),
          CarbonButton.text(onPressed: null, child: Text('Disabled')),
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
    note: "Carbon's icon buttons: ghost at rest, background-hover under a pointer, the selected one on background-selected.",
    children: [
      KitRow(
        children: [
          CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.search),
            semanticLabel: 'Search',
            onPressed: () {},
          ),
          CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.arrowsVertical),
            semanticLabel: 'Sort',
            onPressed: () {},
          ),
          CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.star),
            semanticLabel: 'Starred',
            selected: _starred,
            onPressed: () => setState(() => _starred = !_starred),
          ),
          const CarbonIconButton(
            icon: CarbonIcon(CarbonIcons.trashCan),
            semanticLabel: 'Delete',
            onPressed: null,
          ),
        ],
      ),
    ],
  );
}
