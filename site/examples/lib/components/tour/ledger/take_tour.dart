import 'package:ledger_ui/ledger_ui.dart';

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
  Widget build(BuildContext context) => LedgerTour(
    steps: [
      LedgerTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      LedgerTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const LedgerTourStep(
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
        LedgerButton(const Text('Search'), key: _search, onPressed: () {}),
        LedgerButton(const Text('New task'), key: _add, onPressed: () {}),
        LedgerButton.filled(
          const Text('Take the tour'),
          onPressed: () => setState(() => _step = 0),
        ),
      ],
    ),
  );
}
