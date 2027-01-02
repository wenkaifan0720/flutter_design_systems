import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => MacOs9Scaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.home), label: 'Home'),
      MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}
