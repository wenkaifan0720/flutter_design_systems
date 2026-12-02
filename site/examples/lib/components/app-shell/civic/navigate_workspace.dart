import 'package:material_ui/material_ui.dart' show Icons;
import 'package:civic_ui/civic_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CivicAppShell.branches(
    brand: 'Workspace',
    destinations: const [
      CivicNavigationDestination(
        icon: Icon(Icons.home_outlined),
        label: 'Home',
      ),
      CivicNavigationDestination(icon: Icon(Icons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const CivicScreen(
        topBar: CivicTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const CivicScreen(
        topBar: CivicTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
