import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => BrutalAppShell.branches(
    brand: Text('Workspace'),
    destinations: const [
      BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      BrutalDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const BrutalScreen(body: Center(child: Text('Home page'))),
      (context) => const BrutalScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
