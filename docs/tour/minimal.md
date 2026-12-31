# Tour in Minimal

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/minimal.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/minimal.md) for a note about one thing.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Take a quick tour

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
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
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps.
- `step`: The index of the step that shows; null for no tour.
- `onStepChanged`: Called with the index of the step to show next, and with null at the end of the tour.
- `onFinish`: Called when the reader is done with the last step.
- `onSkip`: Called when the reader leaves the tour early, with its button or Escape.
- `width`: The most the width of the card can be.

API: [MinimalTour](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
