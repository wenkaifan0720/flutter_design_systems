// Navigation: the top bar, the tabs on a rule, and the places as a bar,
// a rail or a side column.
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The navigation page.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: const [_Navigation()],
);

class _Navigation extends StatefulWidget {
  const _Navigation();

  @override
  State<_Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<_Navigation> {
  int tab = 0;
  int place = 1;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Tabs',
        children: [
          CyberdeckTabBar(
            tabs: const ['All', 'Reading', 'Finished', 'To read'],
            selectedIndex: tab,
            semanticLabel: 'Books',
            onChanged: (i) => setState(() => tab = i),
          ),
        ],
      ),
      KitSection(
        title: 'Top bar',
        children: [
          CyberdeckAppBar(
            title: 'Settings',
            onBack: () {},
            readouts: const [
              CyberdeckReadout(label: 'Mode', value: 'Night'),
              CyberdeckReadout(
                label: 'Palette',
                value: 'Acid',
                tone: CyberdeckTagTone.fill,
              ),
            ],
            actions: [
              CyberdeckIconButton(
                icon: const Icon(LucideIcons.search),
                semanticLabel: 'Search',
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
      KitSection(
        title: 'Places',
        note: 'A bar under 600, a rail to 1024, a side column past it.',
        children: [
          SizedBox(
            height: 320,
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: CyberdeckScaffold(
                destinations: const [
                  CyberdeckDestination(
                    icon: LucideIcons.library,
                    label: 'Books',
                  ),
                  CyberdeckDestination(
                    icon: LucideIcons.search,
                    label: 'Search',
                  ),
                  CyberdeckDestination(
                    icon: LucideIcons.chartBar,
                    label: 'Stats',
                  ),
                  CyberdeckDestination(
                    icon: LucideIcons.settings,
                    label: 'Settings',
                  ),
                ],
                selectedIndex: place,
                onDestinationSelected: (i) => setState(() => place = i),
                body: const CyberdeckScreen(
                  scroll: false,
                  body: SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
