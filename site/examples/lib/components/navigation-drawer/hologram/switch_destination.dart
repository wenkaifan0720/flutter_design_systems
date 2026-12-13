import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  static const destinations = [
    HologramDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    HologramDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];
  int selected = 0;

  @override
  // The sidebar takes a quarter of a desktop window; in a narrow one the
  // places stand in the rail.
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          HologramNavigationRail(
            extended: constraints.maxWidth >= 600,
            header: const Text('Workspace'),
            destinations: destinations,
            selectedIndex: selected,
            onDestinationSelected: (next) => setState(() => selected = next),
          ),
          Expanded(
            child: Center(
              child: Text(selected == 0 ? 'Home page' : 'Search page'),
            ),
          ),
        ],
      ),
    ),
  );
}
