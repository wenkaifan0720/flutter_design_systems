import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// The places: a phone's bar, a tablet's rail, a desktop's side column,
/// and a top bar.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: const [_Bars()],
);

const _places = [
  CarbonDestination(icon: CarbonIcon(CarbonIcons.home), label: 'Overview'),
  CarbonDestination(icon: CarbonIcon(CarbonIcons.catalog), label: 'Books'),
  CarbonDestination(icon: CarbonIcon(CarbonIcons.settings), label: 'Settings'),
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
    note: "In Carbon's side nav the current place is on layer-selected with a 3 px border-interactive at its start; a phone's bar and a rail mark it with a 2 px line.",
    card: false,
    gap: CarbonSpacing.spacing06,
    children: [
      CarbonAppBar(
        title: Text('Books'),
        onBack: () {},
        actions: [
          CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.arrowsVertical),
            semanticLabel: 'Sort',
            onPressed: () {},
          ),
        ],
      ),
      CarbonNavigationBar(
        destinations: _places,
        selectedIndex: _at,
        onDestinationSelected: (i) => setState(() => _at = i),
      ),
      // The rail and the side column side by side where they fit, one
      // under the other on a phone.
      Wrap(
        spacing: CarbonSpacing.spacing06,
        runSpacing: CarbonSpacing.spacing06,
        children: [
          SizedBox(
            height: 300,
            child: CarbonNavigationRail(
              destinations: _places,
              selectedIndex: _at,
              onDestinationSelected: (i) => setState(() => _at = i),
            ),
          ),
          SizedBox(
            height: 300,
            child: CarbonSideNavigation(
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
