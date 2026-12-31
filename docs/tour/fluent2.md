# Tour in Fluent

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/fluent2.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) for a note about one thing.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Take a quick tour

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
  Widget build(BuildContext context) => Fluent2Tour(
    steps: [
      Fluent2TourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      Fluent2TourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const Fluent2TourStep(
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
            Fluent2Button(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            Fluent2Button(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `step`: The index of the step to show, from 0; null shows no tour.
- `onStepChanged`: Called with the next step to show, or null when the tour ends.
- `onFinish`: Called when the user finishes the last step.
- `onSkip`: Called when the user ends the tour early, with Skip or Escape.
- `Fluent2TourStep.side`: The side of the target to open on; the other side when there is no room.
- `Fluent2TourStep.targetInteractive`: Whether the target can be pressed during the step.

API: [Fluent2Tour](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Tour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
