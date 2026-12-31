# Tour: `AntTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`AntTooltip`](tooltip.md) for a hint that is always there.
- [`AntPopover`](popover.md) for a note about one thing.

## How it is made

`AntTour(…)`

- `required List<AntTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null while the tour is closed.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, and with null at the end.
- `VoidCallback? onFinish`: Called after the last step.
- `VoidCallback? onSkip`: Called when the user closes the tour before the end.
- `required Widget child`: The page.

## Its pieces

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it is about; null for the middle of the window.
- `required Widget title`: The title.
- `Widget? description`: A text below the title.
- `Widget? cover`: A picture above the title.
- `String? semanticLabel`: The name for a screen reader.
- `AntPlacement placement = AntPlacement.bottom`: Where the card is, beside the `target`.
- `bool targetInteractive = false`: Whether the `target` can be used during this step.

Used with it: [`AntButton`](icon-button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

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
```
