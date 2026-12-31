# Tour in Ant Design

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/ant.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ant.md) for a note about one thing.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Take a quick tour

The page is dimmed except for the part being explained. Next, Back, Skip and Escape move through the tour.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
  Widget build(BuildContext context) => AntTour(
    steps: [
      AntTourStep(
        target: _search,
        title: const Text('Search'),
        description: const Text('Find any task by its words.'),
      ),
      AntTourStep(
        target: _add,
        title: const Text('New task'),
        description: const Text('Add a task to the list.'),
      ),
      const AntTourStep(
        title: Text('All set'),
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
        AntButton(key: _search, onPressed: () {}, child: const Text('Search')),
        AntButton(key: _add, onPressed: () {}, child: const Text('New task')),
        AntButton(
          type: AntButtonType.primary,
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `step`: The index of the current step; null while the tour is closed.
- `onStepChanged`: Called with the index of the next step, and with null at the end.
- `onFinish`: Called after the last step.
- `onSkip`: Called when the user closes the tour before the end.
- `child`: The page.

API: [AntTour](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
