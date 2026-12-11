import 'package:terminal_ui/terminal_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _add = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => TermTour(
    steps: [
      TermTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      TermTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const TermTourStep(
        title: 'All set',
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TermButton(key: _search, label: const Text('Search'), onPressed: () {}),
        TermButton(key: _add, label: const Text('New task'), onPressed: () {}),
        TermButton.filled(
          label: const Text('Take the tour'),
          onPressed: () => setState(() => _step = 0),
        ),
      ],
    ),
  );
}
