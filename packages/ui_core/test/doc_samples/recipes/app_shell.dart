// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../ink_glyphs.dart';

/// The app's shell: a bar on a phone, a rail from 600, a sidebar from 1024,
/// each destination drawn with its glyph and label.
class NotesShell extends StatefulWidget {
  const NotesShell({super.key, required this.branches});

  /// Each destination's first page, in [inkDestinations]' order.
  final List<WidgetBuilder> branches;

  @override
  State<NotesShell> createState() => _NotesShellState();
}

class _NotesShellState extends State<NotesShell> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return RawAdaptiveShell.branches(
      destinations: inkDestinations,
      branches: widget.branches,
      selectedIndex: _selected,
      onDestinationSelected: (index) => setState(() => _selected = index),
      modeForWidth: (width) =>
          RawNavigationMode.fromWidth(width, sidebar: 1024),
      destinationBuilder: (context, destination, details) {
        final color = details.states.contains(WidgetState.selected)
            ? const Color(0xFF2563EB)
            : const Color(0xFF334155);
        final wide = details.mode == RawNavigationMode.sidebar;
        return Padding(
          padding: const EdgeInsets.all(8),
          child: Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            spacing: wide ? 12 : 4,
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color),
                child: destination.icon,
              ),
              Text(destination.label, style: TextStyle(color: color)),
            ],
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
