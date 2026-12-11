import 'package:neumorphism_ui/neumorphism_ui.dart';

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
  Widget build(BuildContext context) => NeumorphicTour(
    steps: [
      NeumorphicTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      NeumorphicTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const NeumorphicTourStep(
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
        NeumorphicButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        NeumorphicButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        NeumorphicButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
