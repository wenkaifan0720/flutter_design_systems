import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          RetroDesktopButton(
            const Text('Search'),
            key: _search,
            onPressed: () {},
          ),
          RetroDesktopButton(
            const Text('New task'),
            key: _add,
            onPressed: () {},
          ),
          RetroDesktopButton(
            const Text('Take the tour'),
            isDefaultAction: true,
            onPressed: () => setState(() => _step = 0),
          ),
        ],
      ),
    ),
  );
}
