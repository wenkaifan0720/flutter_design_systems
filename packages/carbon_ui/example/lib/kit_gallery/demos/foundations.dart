import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// The palettes, the type and the layers.
Widget kitFoundationsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Type, colour and layers',
  sections: const [_Type(), _Palettes(), _Layers(), _Icons()],
);

class _Type extends StatelessWidget {
  const _Type();

  @override
  Widget build(BuildContext context) {
    final t = CarbonTheme.of(context).textTheme;
    return KitSection(
      title: 'Type',
      note: "IBM Plex Sans with Carbon's productive type tokens; IBM Plex Mono for code.",
      gap: CarbonSpacing.spacing03,
      children: [
        Text('Display: Good evening', style: t.heading05),
        Text('Headline: Books', style: t.heading04),
        Text('Title: Remove this book?', style: t.heading03),
        Text('Section: Reading now', style: t.heading02),
        Text('Label: Save book', style: t.label01),
        Text(
          'Body: The orchard is never described from inside.',
          style: t.body01,
        ),
        Text('Small: Leave it empty if you don’t know yet', style: t.label01),
        Text('Figures: 213 of 344 · 62%', style: t.heading04),
      ],
    );
  }
}

class _Palettes extends StatelessWidget {
  const _Palettes();

  @override
  Widget build(BuildContext context) {
    final own = CarbonTheme.of(context).colors;
    // The example's presets where it has them; else the theme's own inks.
    final inks = kitPalettes.isEmpty
        ? [
            ('Ink', [own.interactive, own.layer01, own.background]),
          ]
        : [
            for (final p in kitPalettes)
              (p.label, [...p.swatchesFor(own.brightness).take(3)]),
          ];
    return KitSection(
      title: kitPalettes.isEmpty ? 'Colour' : 'Palettes',
      gap: CarbonSpacing.spacing03,
      children: [
        for (final (label, swatches) in inks)
          Row(
            children: [
              for (final c in swatches)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: CarbonSpacing.spacing02,
                  ),
                  child: SizedBox.square(
                    dimension: 28,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c,
                        border: Border.all(
                          color: CarbonTheme.of(context).colors.borderSubtle01,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: CarbonSpacing.spacing03),
              Text(
                label,
                style: CarbonTheme.of(context).textTheme.bodyCompact01,
              ),
            ],
          ),
      ],
    );
  }
}

class _Layers extends StatelessWidget {
  const _Layers();

  @override
  Widget build(BuildContext context) {
    final c = CarbonTheme.of(context).colors;
    final t = CarbonTheme.of(context).textTheme;
    // Carbon's layers as they nest: each plane one step up from its parent,
    // its fill the one CarbonLayer gives a part at its level.
    Widget plane(String name, Widget? child) => Builder(
      builder: (context) => Container(
        color: CarbonLayer.colorOf(context),
        padding: const EdgeInsets.all(CarbonSpacing.spacing05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: t.label01.copyWith(color: c.textSecondary)),
            if (child != null) ...[
              const SizedBox(height: CarbonSpacing.spacing03),
              CarbonLayer.above(context, child: child),
            ],
          ],
        ),
      ),
    );
    return KitSection(
      title: 'Layers',
      note:
          "Carbon's layering model: each surface one layer up from its "
          'parent, never a shadow; borders 1 px, a selection or focus 2 px.',
      children: [
        CarbonLayer(
          level: 0,
          child: plane(
            'Background',
            plane('Layer 01', plane('Layer 02', plane('Layer 03', null))),
          ),
        ),
        const SizedBox(height: CarbonSpacing.spacing05),
        // Each stroke beside its name, wrapping where a phone is narrow.
        Wrap(
          spacing: CarbonSpacing.spacing06,
          runSpacing: CarbonSpacing.spacing03,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (name, height, color) in [
              ('Hairline', 1.0, c.borderSubtle01),
              ('Rule', 1.0, c.borderStrong01),
              ('Selection', 2.0, c.interactive),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 64, height: height, color: color),
                  const SizedBox(width: CarbonSpacing.spacing03),
                  Text(name, style: t.label01),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _Icons extends StatelessWidget {
  const _Icons();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Icons',
    note: "Carbon's own icons (@carbon/icons), drawn at 16 and 20 as Carbon sizes them.",
    children: [
      KitRow(
        children: [
          CarbonIcon(CarbonIcons.home),
          CarbonIcon(CarbonIcons.book),
          CarbonIcon(CarbonIcons.search),
          CarbonIcon(CarbonIcons.add),
          CarbonIcon(CarbonIcons.edit),
          CarbonIcon(CarbonIcons.trashCan),
          CarbonIcon(CarbonIcons.notification),
          CarbonIcon(CarbonIcons.settings),
          CarbonIcon(CarbonIcons.star),
          CarbonIcon(CarbonIcons.calendar),
          CarbonIcon(CarbonIcons.download),
          CarbonIcon(CarbonIcons.share),
        ],
      ),
      KitRow(
        children: [
          CarbonIcon(CarbonIcons.home, size: 20),
          CarbonIcon(CarbonIcons.book, size: 20),
          CarbonIcon(CarbonIcons.search, size: 20),
          CarbonIcon(CarbonIcons.add, size: 20),
          CarbonIcon(CarbonIcons.notification, size: 20),
          CarbonIcon(CarbonIcons.settings, size: 20),
        ],
      ),
    ],
  );
}
