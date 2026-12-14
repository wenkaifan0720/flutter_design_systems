import 'package:hologram_ui/hologram_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _newTask = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => HologramTour(
    steps: [
      HologramTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by the words in it.'),
      ),
      HologramTourStep(
        target: _newTask,
        title: const Text('New task'),
        body: const Text(
          'Add a task to today; it lands at the top of the list.',
        ),
      ),
      const HologramTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help at any time.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            HologramButton(
              key: _search,
              onPressed: () {},
              child: const Text('Search'),
            ),
            HologramButton(
              key: _newTask,
              onPressed: () {},
              child: const Text('New task'),
            ),
          ],
        ),
        HologramButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
