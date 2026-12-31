# Tour in Studio

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/studio.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/studio.md) for a note about one thing.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Take a quick tour

```dart
import 'package:studio_ui/studio_ui.dart';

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
  Widget build(BuildContext context) => StudioTour(
    steps: [
      StudioTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      StudioTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const StudioTourStep(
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
        StudioButton(const Text('Search'), key: _search, onPressed: () {}),
        StudioButton(const Text('New task'), key: _add, onPressed: () {}),
        StudioButton.lit(
          const Text('Take the tour'),
          onPressed: () => setState(() => _step = 0),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `step`: The index of the step that shows; null shows no tour.
- `onStepChanged`: Called with the index of the step to show, or with null when the tour ends.
- `onFinish`: Called when the tour ends with "Done" on the last step.
- `onSkip`: Called when the tour ends with "Skip" or Escape.
- `width`: The largest width of a step.

API: [StudioTour](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioTour-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the card, to Next, and Tab stays inside. Escape ends the tour, and the focus goes back to where it was.
- **Screen readers.** Each step is read with its title and its place, such as "Search, Step 1 of 3". What is behind the card isn’t read until the tour ends.
- **Direction and type.** The card takes the side of its target that has room, and grows with larger text.
