# Tour: `WeTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`WeTooltip`](tooltip.md) for a hint that is always there.
- [`WePopover`](popover.md) for a note about one thing.

## How it is made

`WeTour(…)`

- `required List<WeTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null when the tour isn't running.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `VoidCallback? onFinish`: Called when the user finishes the last step.
- `VoidCallback? onSkip`: Called when the user skips the rest.
- `required Widget child`: The page.

## Its pieces

`WeTourStep(…)`: A step of a `WeTour`, about one widget of the page.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about; when null, the card is in the middle.
- `required Widget title`: The title.
- `Widget? body`: A text below the title.
- `String? semanticLabel`: What a screen reader says for the step; the texts when null.
- `WeSide side = WeSide.below`: The side of the widget on which the card is, if there is space.
- `bool targetInteractive = false`: Whether the user can use the widget during the step.

Used with it: [`WeButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
  Widget build(BuildContext context) => WeTour(
    steps: [
      WeTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      WeTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const WeTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            WeButton(
              key: _search,
              onPressed: () {},
              child: const Text('Search'),
            ),
            WeButton(
              key: _add,
              onPressed: () {},
              child: const Text('New task'),
            ),
          ],
        ),
        const SizedBox(height: 44),
        WeButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
