import 'package:material_ui/material_ui.dart' show Icons;
import 'package:carbon_ui/carbon_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CarbonScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      CarbonDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
      CarbonDestination(icon: Icon(Icons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const CarbonScreen(body: Center(child: Text('Home page'))),
      (context) => const CarbonScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
