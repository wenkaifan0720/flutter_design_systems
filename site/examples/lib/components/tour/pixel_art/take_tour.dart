import 'package:pixel_art_ui/pixel_art_ui.dart';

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
  Widget build(BuildContext context) {
    final gap = PixelGrid.of(context).art(6);
    return PixelTour(
      steps: [
        PixelTourStep(
          target: _search,
          title: const Text('Search'),
          body: const Text('Find any task by its words.'),
        ),
        PixelTourStep(
          target: _add,
          title: const Text('New task'),
          body: const Text('Add a task to the list.'),
        ),
        const PixelTourStep(
          title: Text('All set'),
          body: Text('Take the tour again from Help.'),
        ),
      ],
      step: _step,
      onStepChanged: (step) => setState(() => _step = step),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          PixelButton(
            key: _search,
            onPressed: () {},
            child: const Text('Search'),
          ),
          PixelButton(
            key: _add,
            onPressed: () {},
            child: const Text('New task'),
          ),
          PixelButton.primary(
            onPressed: () => setState(() => _step = 0),
            child: const Text('Take the tour'),
          ),
        ],
      ),
    );
  }
}
