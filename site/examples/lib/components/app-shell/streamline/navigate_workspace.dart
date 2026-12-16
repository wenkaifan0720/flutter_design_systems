import 'package:streamline_ui/streamline_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => StreamlineScaffold(
    header: const Text('Workspace'),
    destinations: const [
      StreamlineDestination(
        icon: StreamlineIcon(StreamlineIcons.home),
        label: 'Home',
      ),
      StreamlineDestination(
        icon: StreamlineIcon(StreamlineIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
