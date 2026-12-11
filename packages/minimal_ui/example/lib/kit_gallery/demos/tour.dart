/// A tour: a short look round a screen, one part at a time.
library;

import 'package:minimal_ui/minimal_ui.dart';

/// A tour of a small screen: its search, its new-task button, a last word.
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
  Widget build(BuildContext context) => MinimalTour(
    steps: [
      MinimalTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      MinimalTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const MinimalTourStep(
        title: 'All set',
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: MinimalSpacing.s8,
      runSpacing: MinimalSpacing.s8,
      children: [
        MinimalButton(
          key: _search,
          variant: MinimalButtonVariant.secondary,
          onPressed: () {},
          child: const Text('Search'),
        ),
        MinimalButton(
          key: _add,
          variant: MinimalButtonVariant.secondary,
          onPressed: () {},
          child: const Text('New task'),
        ),
        MinimalButton(
          variant: MinimalButtonVariant.secondary,
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
