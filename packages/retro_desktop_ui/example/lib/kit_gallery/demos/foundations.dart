/// The theme's type and colours and the page frame: a desktop of windows, tiled from 1024 wide and stacked on a phone.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../kit.dart';
// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../demo_art.dart';

Widget kitFoundationsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Type, colour and the page frame',
  sections: [
    kitSection('Type', children: [const _Type()]),
    kitSection('Colour', children: [const _Swatches()]),
    kitSection('Your own colour', children: [const _Palettes()]),
    kitSection(
      'Keyboard and pointer states',
      children: [const _InteractionStates()],
    ),
    kitSection('An object beside its words', children: [kitSpecimenBeside()]),
  ],
);

/// The type scale, for the example's Type and colour page.
Widget kitTypeSamples() => const _Type();

/// The palette's swatches, for the example's Type and colour page.
Widget kitColourSamples() => const _Swatches();

/// The six palettes in the current brightness, for the example's Type and colour page.
Widget kitPaletteSamples() => const _Palettes();

/// Every pointer and keyboard state on one row, for the example's overview.
Widget kitStateSamples() => const _InteractionStates();

class _InteractionStates extends StatefulWidget {
  const _InteractionStates();
  @override
  State<_InteractionStates> createState() => _InteractionStatesState();
}

class _InteractionStatesState extends State<_InteractionStates> {
  int count = 0;
  // The look's own button shows each state on its face (the ring on focus, the bevel turned in while held, grey words
  // when unavailable): a hand-drawn paper box read as a text field, and bare grey words as a caption.
  @override
  Widget build(BuildContext context) => Wrap(
    // The count on the buttons' middle, as words beside a control sit.
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      RetroDesktopButton(
        Text('Activate'),
        onPressed: () => setState(() => count++),
      ),
      const RetroDesktopButton(Text('Disabled'), onPressed: null),
      Text('Tab to it, then Enter or Space. Activations: $count'),
    ],
  );
}

Widget kitSpecimenBeside() => KitBeside(
  object: RetroDesktopDeskArt(RetroDesktopDeskMark.disk),
  child: RetroDesktopDescriptionList([
    RetroDesktopFact('Holds', '1.4 GB'),
    RetroDesktopFact('Free', '3.6 GB'),
  ]),
);

class _Type extends StatelessWidget {
  const _Type();
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context).textTheme;
    return KitColumn(
      gap: 8,
      children: [
        Text('14:40', style: t.big),
        Text('A big title', style: t.title),
        Text('A head', style: t.head),
        Text('The chrome of a window', style: t.chrome),
        Text('Words to read, set for a long line.', style: t.read),
        Text('Body words, for what a person reads.', style: t.body),
        Text('Small words, the line under a title.', style: t.meta),
        Text('1,204.50  09:14', style: t.figure),
      ],
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches();
  @override
  Widget build(BuildContext context) {
    final c = RetroDesktopTheme.of(context).colors;
    final colours = <(String, Color)>[
      ('Desk', c.desktop),
      ('Window', c.platinum),
      ('Paper', c.paper),
      ('Lit', c.highlight),
      ('Tint', c.highlightContainer),
      ('Hatch', c.hatch),
      ('Edge', c.outline),
      ('Ink', c.text),
    ];
    // As many columns as the longest name fits whole (at twice the text size four broke "Window" in two).
    final meta = RetroDesktopTheme.of(context).textTheme.meta;
    final scaler = MediaQuery.textScalerOf(context);
    final widest = colours.fold(0.0, (w, e) {
      final p = TextPainter(
        text: TextSpan(text: e.$1, style: meta),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = p.width;
      p.dispose();
      return width > w ? width : w;
    });
    return LayoutBuilder(
      builder: (context, box) => KitGrid(
        columns: box.hasBoundedWidth
            ? ((box.maxWidth + 8) / (widest.ceilToDouble() + 8)).floor().clamp(
                1,
                4,
              )
            : 4,
        gap: 8,
        runGap: 8,
        children: [
          for (final (name, colour) in colours)
            KitColumn(
              gap: 4,
              children: [
                SizedBox(
                  height: 40,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colour,
                      border: Border.all(color: c.outline),
                    ),
                  ),
                ),
                Text(name, style: meta),
              ],
            ),
        ],
      ),
    );
  }
}

// Each palette in the page's brightness, its name over its desk, window, paper, highlight, tint and ink: Classic beside
// two of an app's own, each from one colour (RetroDesktopThemeData.from).
List<(String, RetroDesktopThemeData)> _palettesAt(Brightness b) => [
  ('Classic', RetroDesktopThemeData.classic(b)),
  (
    'from(primary: teal)',
    RetroDesktopThemeData.from(
      primary: b == Brightness.dark
          ? const Color(0xFF5FD3E0)
          : const Color(0xFF00626F),
      brightness: b,
    ),
  ),
  (
    'from(primary: plum)',
    RetroDesktopThemeData.from(
      primary: b == Brightness.dark
          ? const Color(0xFFFF8FBC)
          : const Color(0xFFA81C57),
      brightness: b,
    ),
  ),
];

class _Palettes extends StatelessWidget {
  const _Palettes();
  @override
  Widget build(BuildContext context) {
    final theme = RetroDesktopTheme.of(context);
    final c = theme.colors;
    final caption = theme.textTheme.caption.copyWith(color: c.text);
    return KitColumn(
      gap: 8,
      children: [
        for (final (name, palette) in _palettesAt(c.brightness))
          KitColumn(
            gap: 4,
            children: [
              Text(name, style: caption),
              ExcludeSemantics(
                child: SizedBox(
                  height: 24,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: Border.all(color: c.outline),
                    ),
                    // A hairline between the swatches, so like ones (the night's desk, window and paper) stay apart.
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, colour) in _strip(
                          palette.colors,
                        ).indexed) ...[
                          if (i > 0)
                            SizedBox(
                              width: 1,
                              child: ColoredBox(color: c.outline),
                            ),
                          Expanded(child: ColoredBox(color: colour)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  static List<Color> _strip(RetroDesktopColors p) => [
    p.desktop,
    p.platinum,
    p.paper,
    p.highlight,
    p.highlightContainer,
    p.text,
  ];
}
