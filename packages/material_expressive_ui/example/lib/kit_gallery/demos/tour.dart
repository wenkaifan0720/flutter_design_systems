/// A tour: a short look round a screen, one part at a time.
library;

import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../kit.dart';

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
  Widget build(BuildContext context) =>
      kitSection('Tour', children: <Widget>[_tour()]);

  Widget _tour() => ExpressiveTour(
    steps: [
      ExpressiveTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      ExpressiveTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const ExpressiveTourStep(
        title: 'All set',
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ExpressiveOutlinedButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        ExpressiveOutlinedButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        ExpressiveOutlinedButton(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
