import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CyberdeckScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      CyberdeckDestination(icon: Icons.home_outlined, label: 'Home'),
      CyberdeckDestination(icon: Icons.search, label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const CyberdeckScreen(body: Center(child: Text('Home page'))),
      (context) => const CyberdeckScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
