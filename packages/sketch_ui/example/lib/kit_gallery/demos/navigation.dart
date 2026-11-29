import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The places: a phone's bar, a tablet's rail, a desktop's side column,
/// and a top bar.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: const [_Bars()],
);

const _places = [
  SketchDestination(icon: LucideIcons.house, label: 'Overview'),
  SketchDestination(icon: LucideIcons.libraryBig, label: 'Books'),
  SketchDestination(icon: LucideIcons.settings, label: 'Settings'),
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
        title: 'Books',
        onBack: () {},
        actions: [
          SketchIconButton(
            icon: const Icon(LucideIcons.arrowUpDown),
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
