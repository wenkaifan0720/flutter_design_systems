import 'package:terminal_ui/terminal_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => TermScaffold.branches(
    title: Text('workspace'),
    destinations: const [
      TermNavigationDestination(label: Text('home'), glyph: Text('~')),
      TermNavigationDestination(label: Text('search'), glyph: Text('/')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) =>
          const TermScreen(title: Text('home'), body: Text('home page')),
      (context) =>
          const TermScreen(title: Text('search'), body: Text('search page')),
    ],
  );
}
