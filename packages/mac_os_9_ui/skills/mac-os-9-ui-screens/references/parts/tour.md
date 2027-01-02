# Tour: `MacOs9Tour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`MacOs9Tooltip`](tooltip.md) for a hint that is always there.
- [`MacOs9Popover`](popover.md) for a note about one thing.

## How it is made

`MacOs9Tour(…)`

- `required List<MacOs9TourStep> steps`: The steps, in order.
- `required int? step`: The step that shows, or null while there is no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or with null at the end.
- `VoidCallback? onFinish`: Called when the user has seen the last step.
- `VoidCallback? onSkip`: Called when the user closes the window before the last step.
- `double width = 260`: The width of a step's window.
- `required Widget child`: The screen.

## Its pieces

`MacOs9TourStep(…)`: A step of a `MacOs9Tour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about.
- `required Widget title`: What the step is about, in the title of its window.
- `Widget? body`: What there is to know about it.
- `String? semanticLabel`: What a screen reader calls the step.
- `bool targetInteractive = false`: Whether the user can press `target` during the step.

Used with it: [`MacOs9Button`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
  Widget build(BuildContext context) => MacOs9Tour(
    steps: [
      MacOs9TourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      MacOs9TourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const MacOs9TourStep(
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
        MacOs9Button(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        MacOs9Button(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        MacOs9Button(
          isDefault: true,
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
