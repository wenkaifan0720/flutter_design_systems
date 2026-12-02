import 'package:neumorphism_ui/neumorphism_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => NeumorphicAppShell(
    header: const NeumorphicBrandRow(name: Text('Workspace')),
    destinations: const [
      NeumorphicDestination(
        label: Text('Home'),
        icon: Icon(NeumorphicGlyphs.house),
      ),
      NeumorphicDestination(
        label: Text('Search'),
        icon: Icon(NeumorphicGlyphs.search),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
