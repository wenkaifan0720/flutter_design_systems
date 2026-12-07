import 'package:material_ui/material_ui.dart' show Icons;
import 'package:gloss_ui/gloss_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => GlossAppShell(
    header: const GlossBrand('Workspace'),
    destinations: const [
      GlossDestination(label: Text('Home'), icon: Icon(Icons.home_outlined)),
      GlossDestination(label: Text('Search'), icon: Icon(Icons.search)),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const GlossScreen(
        topBar: GlossTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const GlossScreen(
        topBar: GlossTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
