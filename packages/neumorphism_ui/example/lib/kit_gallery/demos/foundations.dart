/// The theme's type and colours and the page frame: NeumorphicRow's spans give a desktop its columns and stack on a phone.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';
import '../kit_grid.dart';

Widget kitFoundationsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Type, colour and the page frame',
  sections: [
    kitSection('Type', children: [const _Type()]),
    kitSection('The colours a page may read', children: [const _Swatches()]),
    kitSection('Palettes', children: [const _Palettes()]),
    kitSection(
      'The page frame',
      children: [
        const NeumorphicRow(
          spans: [7, 5],
          children: [
            NeumorphicCard(
              title: Text('Seven'),
              children: [
                NeumorphicKvRow(
                  label: Text('Spans'),
                  value: Text('7 of 12'),
                  isFirst: true,
                ),
              ],
            ),
            NeumorphicCard(
              title: Text('Five'),
              children: [
                NeumorphicKvRow(
                  label: Text('Spans'),
                  value: Text('5 of 12'),
                  isFirst: true,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

/// The look's palettes in the page's brightness, for the example's Type and colour page.
Widget kitPaletteSamples() => const _Palettes();

class _Type extends StatelessWidget {
  const _Type();
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text('21.5', style: t.figure),
        Text('A page title', style: t.page),
        Text('A value', style: t.value),
        Text('A row title', style: t.title),
        Text('Body words, for what a person reads.', style: t.body),
        Text('A caption, the line under a title.', style: t.caption),
        Text('A small label', style: t.micro),
      ],
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches();
  @override
  Widget build(BuildContext context) {
    final c = NeumorphicTheme.of(context).colors;
    final colours = <(String, Color)>[
      ('Wall', c.background),
      ('Face', c.surfaceStart),
      ('Well', c.wellStart),
      ('Rim', c.innerHighlight),
      ('Ink', c.text),
      ('Second ink', c.textSecondary),
      ('Third ink', c.textTertiary),
      ('Lamp', c.art.lamp),
    ];
    return kitGrid(
      columns: 4,
      gap: 10,
      runGap: 10,
      children: [
        for (final (name, colour) in colours)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              SizedBox(
                height: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colour,
                    borderRadius: BorderRadius.circular(NeumorphicRadii.cap),
                    border: Border.all(color: c.quiet),
                  ),
                ),
              ),
              NeumorphicLabel(name),
            ],
          ),
      ],
    );
  }
}

// Each of the look's palettes (Porcelain first) in the page's brightness: its swatch and name over its
// wall, face, well, pigment, the pigment's words and the ink, a hairline between like ones so they stay apart.
/// Porcelain as a palette choice names it: its accent and its wall, by day and by night.
final RawNamedPalette kitPorcelainPalette = RawNamedPalette(
  id: 'porcelain',
  label: 'Porcelain',
  swatches: [
    NeumorphicThemeData.porcelain().colors.accent,
    NeumorphicThemeData.porcelain().colors.background,
  ],
  darkSwatches: [
    NeumorphicThemeData.porcelain(Brightness.dark).colors.accent,
    NeumorphicThemeData.porcelain(Brightness.dark).colors.background,
  ],
);

// A palette's colours by its id in one appearance.
NeumorphicColors _coloursOf(String id, Brightness brightness) {
  return NeumorphicThemeData.porcelain(brightness).colors;
}

class _Palettes extends StatelessWidget {
  const _Palettes();
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final brightness = c.dark ? Brightness.dark : Brightness.light;
    final corner = BorderRadius.circular(NeumorphicRadii.cap);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            for (final palette in [kitPorcelainPalette])
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  // Its name beside its swatch, as a palette choice shows it.
                  Row(
                    spacing: 16,
                    children: [
                      NeumorphicPaletteSwatch(palette, size: 20),
                      Expanded(
                        child: Text(
                          palette.id[0].toUpperCase() + palette.id.substring(1),
                          style: t.textTheme.caption.copyWith(color: c.text),
                        ),
                      ),
                    ],
                  ),
                  ExcludeSemantics(
                    child: SizedBox(
                      height: 24,
                      child: DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: corner,
                          border: Border.all(color: c.edge),
                        ),
                        child: ClipRRect(
                          borderRadius: corner,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (i, colour) in _strip(
                                _coloursOf(palette.id, brightness),
                              ).indexed) ...[
                                if (i > 0)
                                  SizedBox(
                                    width: 1,
                                    child: ColoredBox(color: c.edge),
                                  ),
                                Expanded(child: ColoredBox(color: colour)),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static List<Color> _strip(NeumorphicColors p) => [
    p.background,
    p.surfaceStart,
    p.wellStart,
    p.accent,
    p.accentText,
    p.text,
  ];
}
