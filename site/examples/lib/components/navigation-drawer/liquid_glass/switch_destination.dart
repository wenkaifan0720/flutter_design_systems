import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  // A split view: the sidebar beside the page on a wide window; on a narrow one only the page shows.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: GlassSplitView(
      sidebar: GlassSidebar<int>(
        title: const Text('Workspace'),
        value: selected,
        onChanged: (next) => setState(() => selected = next),
        sections: const [
          GlassSidebarSection(
            items: [
              GlassSidebarItem(
                value: 0,
                icon: Icon(CupertinoIcons.house),
                label: Text('Home'),
              ),
              GlassSidebarItem(
                value: 1,
                icon: Icon(CupertinoIcons.search),
                label: Text('Search'),
              ),
            ],
          ),
        ],
      ),
      // After Hide Sidebar, the page's bar starts with Show Sidebar.
      detail: Column(
        children: [
          GlassNavigationBar(
            // Nothing scrolls under this bar.
            scrollEdge: false,
            title: Text(selected == 0 ? 'Home' : 'Search'),
          ),
          // The page goes on under the sidebar, which is part of its safe area.
          Expanded(
            child: SafeArea(
              top: false,
              child: Center(
                child: Text(selected == 0 ? 'Home page' : 'Search page'),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
