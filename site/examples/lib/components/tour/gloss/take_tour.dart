import 'package:gloss_ui/gloss_ui.dart';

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
  Widget build(BuildContext context) => GlossTour(
    steps: [
      GlossTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      GlossTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const GlossTourStep(
        title: 'All set',
        body: 'Take the tour again from Help at any time.',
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
            GlossButton(key: _search, onPressed: () {}, child: Text('Search')),
            GlossButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        GlossButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
