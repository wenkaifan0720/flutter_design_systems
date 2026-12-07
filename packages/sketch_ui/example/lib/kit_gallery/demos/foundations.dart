import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';

/// The palettes, the type and the pencil.
Widget kitFoundationsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Type, colour and the pencil',
  sections: const [_Type(), _Palettes(), _Pencil()],
);

class _Type extends StatelessWidget {
  const _Type();

  @override
  Widget build(BuildContext context) {
    final t = SketchTheme.of(context).textTheme;
    return KitSection(
      title: 'Type',
      note: 'Titles and labels in the hand (Caveat); words and numbers in a calm print (Shantell Sans).',
      gap: SketchSpacing.small,
      children: [
        Text('Display: Good evening', style: t.display),
        Text('Headline: Books', style: t.headline),
        Text('Title: Remove this book?', style: t.title),
        Text('Section: Reading now', style: t.section),
        Text('Label: Save book', style: t.label),
        Text(
          'Body: The orchard is never described from inside.',
          style: t.body,
        ),
        Text('Small: Leave it empty if you don’t know yet', style: t.bodySmall),
        Text('Figures: 213 of 344 · 62%', style: t.figure),
      ],
    );
  }
}

class _Palettes extends StatelessWidget {
  const _Palettes();

  @override
  Widget build(BuildContext context) {
    final own = SketchTheme.of(context).colors;
    // The example's presets where it has them; else the theme's own inks.
    final inks = kitPalettes.isEmpty
        ? [
            ('Blue', [own.accent, own.pencil, own.paper]),
          ]
        : [
            for (final p in kitPalettes)
              (p.label, [...p.swatchesFor(own.brightness).take(3)]),
          ];
    return KitSection(
      title: kitPalettes.isEmpty ? 'Colour' : 'Palettes',
      gap: SketchSpacing.small,
      children: [
        for (final (label, swatches) in inks)
          Row(
            children: [
              for (final c in swatches)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: SketchSpacing.tight,
                  ),
                  child: SizedBox.square(
                    dimension: 28,
                    child: SketchFrame(
                      decoration: SketchDecoration(
                        fill: c,
                        edge: SketchTheme.of(context).colors.pencil,
                        stroke: 1.2,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: SketchSpacing.small),
              Text(label, style: SketchTheme.of(context).textTheme.label),
            ],
          ),
      ],
    );
  }
}

class _Pencil extends StatelessWidget {
  const _Pencil();

  @override
  Widget build(BuildContext context) {
    final c = SketchTheme.of(context).colors;
    final t = SketchTheme.of(context).textTheme;
    Widget shape(String name, SketchDecoration ink, Size size) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.fromSize(
          size: size,
          child: SketchFrame(decoration: ink),
        ),
        const SizedBox(height: SketchSpacing.small),
        Text(name, style: t.bodySmall),
      ],
    );
    return KitSection(
      title: 'The pencil',
      note: 'A line round a regular shape, wobbling at most 4% of its short side; a second pass for emphasis; hatching for a patch.',
      children: [
        Wrap(
          spacing: SketchSpacing.large,
          runSpacing: SketchSpacing.large,
          children: [
            shape(
              'Box',
              SketchDecoration(fill: c.surface, edge: c.pencil),
              const Size(96, 56),
            ),
            shape(
              'Pill',
              SketchDecoration(round: true, fill: c.surface, edge: c.pencil),
              const Size(96, 40),
            ),
            shape(
              'Circle',
              SketchDecoration(round: true, fill: c.surface, edge: c.pencil),
              const Size(48, 48),
            ),
            shape(
              'Twice',
              SketchDecoration(fill: c.surface, edge: c.accent, emphasis: 1),
              const Size(96, 56),
            ),
            shape(
              'Hatched',
              SketchDecoration(
                round: true,
                fill: c.surface,
                edge: c.accent,
                hatch: c.accent,
              ),
              const Size(96, 40),
            ),
          ],
        ),
      ],
    );
  }
}
