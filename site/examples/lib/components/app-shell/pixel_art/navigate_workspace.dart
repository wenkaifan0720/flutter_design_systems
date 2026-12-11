import 'package:pixel_art_ui/pixel_art_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PixelScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Home'),
      PixelDestination(icon: PixelIcon(PixelIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}
