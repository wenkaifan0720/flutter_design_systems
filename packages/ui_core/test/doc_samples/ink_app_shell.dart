// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class InkAppShell extends StatefulWidget {
  const InkAppShell({
    super.key,
    required this.destinations,
    required this.branches,
  });

  final List<RawNavigationDestination> destinations;

  /// Each destination's first page.
  final List<WidgetBuilder> branches;

  @override
  State<InkAppShell> createState() => _InkAppShellState();
}

class _InkAppShellState extends State<InkAppShell> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return RawAdaptiveShell.branches(
      destinations: widget.destinations,
      branches: widget.branches,
      selectedIndex: _selected,
      onDestinationSelected: (index) => setState(() => _selected = index),
      // A bar under 600, a rail to 1024, a sidebar from there.
      modeForWidth: (width) =>
          RawNavigationMode.fromWidth(width, sidebar: 1024),
      destinationBuilder: (context, destination, details) {
        final selected = details.states.contains(WidgetState.selected);
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            destination.label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF334155),
            ),
          ),
        );
      },
      navigationBuilder: (context, details) => switch (details.mode) {
        RawNavigationMode.bar || RawNavigationMode.top => SafeArea(
          child: Row(
            children: [
              for (final destination in details.destinations)
                Expanded(child: destination),
            ],
          ),
        ),
        // On a phone held sideways it scrolls, clear of the notch.
        RawNavigationMode.rail ||
        RawNavigationMode.sidebar => RawNavigationSafeArea(
          child: SizedBox(
            width: details.mode == RawNavigationMode.rail ? 80 : 240,
            child: SafeArea(
              child: SingleChildScrollView(
                primary: false,
                child: Column(children: details.destinations),
              ),
            ),
          ),
        ),
      },
    );
  }
}
