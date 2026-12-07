import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:ui_core/ui_core.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CyberdeckDestination(icon: Icon(Icons.home_outlined), label: Text('Home')),
    CyberdeckDestination(icon: Icon(Icons.search), label: Text('Search')),
  ];

  // Cyberdeck's places stand in its scaffold, which picks the sidebar for the
  // window's width; here it is held to the sidebar.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: CyberdeckScaffold(
      modeForWidth: (_) => RawNavigationMode.sidebar,
      header: const Text('Workspace'),
      destinations: destinations,
      selectedIndex: selected,
      onDestinationSelected: (next) => setState(() => selected = next),
      body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
    ),
  );
}
