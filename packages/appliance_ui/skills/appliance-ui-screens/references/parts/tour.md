# Tour: `ApplianceTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`ApplianceTooltip`](tooltip.md) for a hint that is always there.
- [`AppliancePopover`](popover.md) for a note about one thing.

## How it is made

`ApplianceTour(…)`

- `required List<ApplianceTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the step to show, or null when the tour ends.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the user ends the tour at its last step.
- `VoidCallback? onSkip`: Called when the user ends the tour early.

## Its pieces

`ApplianceTourStep(…)`: A step of an `ApplianceTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about; null for none.
- `required String title`: The title, which a screen reader reads with the place of the step.
- `required String body`: The text below the title.
- `Widget? media`: A picture above the title; null for none.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the widget where the step stands; it takes the other side when there is no room.
- `bool targetInteractive = false`: Whether the widget can be used during the step.

Used with it: [`ApplianceButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
  Widget build(BuildContext context) => ApplianceTour(
    steps: [
      ApplianceTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      ApplianceTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const ApplianceTourStep(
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
            ApplianceButton(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            ApplianceButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        ApplianceButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
