import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';

/// The places: a phone's bar, a tablet's rail, a desktop's side column,
/// and a top bar.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: const [
    _Bars(),
    KitSection(title: 'On this page', children: [_Contents()]),
  ],
);

const _places = [
  SketchDestination(icon: SketchIcon(SketchIcons.house), label: 'Overview'),
  SketchDestination(icon: SketchIcon(SketchIcons.libraryBig), label: 'Books'),
  SketchDestination(icon: SketchIcon(SketchIcons.settings), label: 'Settings'),
];

class _Bars extends StatefulWidget {
  const _Bars();

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> {
  int _at = 0;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Places',
    note: 'The current place has a loop drawn round its glyph; in the side column it is drawn round in a box, twice.',
    card: false,
    gap: SketchSpacing.large,
    children: [
      SketchAppBar(
        title: Text('Books'),
        onBack: () {},
        actions: [
          SketchIconButton(
            icon: const SketchIcon(SketchIcons.arrowUpDown),
            semanticLabel: 'Sort',
            onPressed: () {},
          ),
        ],
      ),
      SketchNavigationBar(
        destinations: _places,
        selectedIndex: _at,
        onDestinationSelected: (i) => setState(() => _at = i),
      ),
      // The rail and the side column side by side where they fit, one
      // under the other on a phone.
      Wrap(
        spacing: SketchSpacing.large,
        runSpacing: SketchSpacing.large,
        children: [
          SizedBox(
            height: 300,
            child: SketchNavigationRail(
              destinations: _places,
              selectedIndex: _at,
              onDestinationSelected: (i) => setState(() => _at = i),
            ),
          ),
          SizedBox(
            height: 300,
            child: SketchSideNavigation(
              destinations: _places,
              selectedIndex: _at,
              onDestinationSelected: (i) => setState(() => _at = i),
              header: const Text('Shelf'),
            ),
          ),
        ],
      ),
    ],
  );
}

const _guide = [
  (
    'What to bring',
    'A soft pencil, a hard one and paper that takes a rubber well.',
  ),
  (
    'Begin with boxes',
    'Everything you see fits in a box. Draw those first, and lightly.',
  ),
  (
    'Look longer than you draw',
    'Two looks for each line. The hand follows, if you let it.',
  ),
  (
    'Shade at the end',
    'One side is darker, and it is the same side everywhere.',
  ),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: SketchContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              SketchSectionHeader(Text(title)),
              Text(text),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
