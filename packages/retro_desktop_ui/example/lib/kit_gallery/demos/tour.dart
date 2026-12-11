/// A tour: a short look round a screen, one part at a time.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

/// A tour of a small screen: its search, its new-task button, a last word.
Widget kitSpecimenTour() => const KitTourDemo();

/// A tour of three steps, started by its button.
class KitTourDemo extends StatefulWidget {
  /// A row of buttons and the tour round them.
  const KitTourDemo({super.key});

  @override
  State<KitTourDemo> createState() => _KitTourDemoState();
}

class _KitTourDemoState extends State<KitTourDemo> {
  final _search = GlobalKey();
  final _add = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => RetroDesktopTour(
    steps: [
      RetroDesktopTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      RetroDesktopTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const RetroDesktopTourStep(
        title: 'All set',
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        RetroDesktopButton(
          const Text('Search'),
          key: _search,
          onPressed: () {},
        ),
        RetroDesktopButton(const Text('New task'), key: _add, onPressed: () {}),
        RetroDesktopButton(
          const Text('Take the tour'),
          onPressed: () => setState(() => _step = 0),
        ),
      ],
    ),
  );
}
