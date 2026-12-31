# Tour: `PolariscopeTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`PolariscopeTooltip`](tooltip.md) for a hint that is always there.
- [`PolariscopePopover`](popover.md) for a note about one thing.

## How it is made

`PolariscopeTour(…)`

- `required List<PolariscopeTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the user finishes the last step.
- `VoidCallback? onSkip`: Called when the user skips the rest.

## Its pieces

`PolariscopeTourStep(…)`: A step of a `PolariscopeTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about; when null, the card is in the middle.
- `required Widget title`: The title.
- `Widget? body`: A text below the title.
- `String? semanticLabel`: What a screen reader reads for the step.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target that the card is on, when there is room.
- `bool targetInteractive = false`: Whether the target can be used during the step.

Used with it: [`PolariscopeButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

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
```
