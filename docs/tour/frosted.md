# Tour in Frosted Glass

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/frosted.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/frosted.md) for a note about one thing.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Take a quick tour

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
  Widget build(BuildContext context) => FrostedTour(
    steps: [
      FrostedTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      FrostedTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const FrostedTourStep(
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
            FrostedButton.glass(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            FrostedButton.glass(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        FrostedButton(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps.
- `step`: The index of the current step; null for no tour.
- `onStepChanged`: Called with the index of the next step, or null at the end.
- `onFinish`: Called when the last step is finished.
- `onSkip`: Called when the tour is ended early by Skip or Escape.
- `FrostedTourStep.side`: The side of the target on which the card is, or the other where there is more space.
- `FrostedTourStep.targetInteractive`: Whether the target can be pressed during the step.

API: [FrostedTour](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
