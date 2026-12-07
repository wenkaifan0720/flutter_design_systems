import 'package:material_ui/material_ui.dart' show Icons;
import 'package:appliance_ui/appliance_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ApplianceScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      ApplianceDestination(
        icon: Icon(Icons.home_outlined),
        label: Text('Home'),
      ),
      ApplianceDestination(icon: Icon(Icons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
