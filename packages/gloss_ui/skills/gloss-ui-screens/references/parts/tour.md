# Tour: `GlossTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`GlossTooltip`](tooltip.md) for a hint that is always there.
- [`GlossPopover`](popover.md) for a note about one thing.

## How it is made

`GlossTour(…)`

- `required List<GlossTourStep> steps`: The steps, in order.
- `required int? step`: The current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the step to show next; null when the tour ends.
- `required Widget child`: The screen it shows.
- `VoidCallback? onFinish`: Called when the last step is finished.
- `VoidCallback? onSkip`: Called when Skip or Escape ends it early.

## Its pieces

`GlossTourStep(…)`: One step of a `GlossTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it is about; null for none.
- `required String title`: The step's title.
- `required String body`: What the card says.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target the card stands on, where it has room.
- `bool targetInteractive = false`: Whether the target can be used during the step.

Used with it: [`GlossButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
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
```
