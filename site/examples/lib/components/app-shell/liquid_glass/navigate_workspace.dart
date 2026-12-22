import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  // A phone's shell: the page fills the window and the tab bar floats over its foot.
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
      ),
      PositionedDirectional(
        start: 0,
        end: 0,
        bottom: 0,
        child: SafeArea(
          top: false,
          child: GlassTabBar(
            semanticLabel: 'Workspace',
            index: selected,
            onChanged: (next) => setState(() => selected = next),
            tabs: const [
              GlassTab(label: 'Home', icon: Icon(CupertinoIcons.house_fill)),
              GlassTab(label: 'Search', icon: Icon(CupertinoIcons.search)),
            ],
          ),
        ),
      ),
    ],
  );
}
