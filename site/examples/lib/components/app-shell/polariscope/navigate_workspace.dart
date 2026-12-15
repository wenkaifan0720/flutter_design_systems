import 'package:polariscope_ui/polariscope_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PolariscopeScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.home),
        label: 'Home',
      ),
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}
