# Tour in Polariscope

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/polariscope.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/polariscope.md) for a note about one thing.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Take a quick tour

The scrim leaves a hole round the target; the card's Next, Back and Skip keys and Escape move through the tour.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
  Widget build(BuildContext context) => PolariscopeTour(
    steps: [
      PolariscopeTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      PolariscopeTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const PolariscopeTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PolariscopeButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        PolariscopeButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        PolariscopeButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The stops: each a `PolariscopeTourStep` with a target key, a title and a body; a step without a target stands in the middle.
- `step`: The step shown; null: no tour.
- `onStepChanged`: Receives the next step, or null when the tour ends.
- `child`: The page the tour runs over.
- `onFinish`: Called after the last step.
- `onSkip`: Called when the tour is skipped.

API: [PolariscopeTour](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
