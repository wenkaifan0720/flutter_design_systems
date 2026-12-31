# Tour: `RetroDesktopTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`RetroDesktopTooltip`](tooltip.md) for a hint that is always there.
- [`RetroDesktopPopover`](popover.md) for a note about one thing.

## How it is made

`RetroDesktopTour(…)`

- `required List<RetroDesktopTourStep> steps`: The steps.
- `required int? step`: The current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or with null when the tour ends.
- `VoidCallback? onFinish`: Called when "Done" is pressed at the last step.
- `VoidCallback? onSkip`: Called when the tour is skipped, or closed with Escape.
- `double width = 320`: The greatest width of the panel.
- `required Widget child`: The screen.

## Its pieces

`RetroDesktopTourStep(…)`: A step of a `RetroDesktopTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it is about.
- `required String title`: The title.
- `Widget? description`: The text below the title.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the widget where the panel is, if there is space.
- `bool targetInteractive = false`: Whether one can use the widget during the step.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
  Widget build(BuildContext context) => RetroDesktopTour(
    steps: [
      RetroDesktopTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      RetroDesktopTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const RetroDesktopTourStep(
        title: 'All set',
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: RetroDesktopSurface(
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          RetroDesktopButton(
            const Text('Search'),
            key: _search,
            onPressed: () {},
          ),
          RetroDesktopButton(
            const Text('New task'),
            key: _add,
            onPressed: () {},
          ),
          RetroDesktopButton(
            const Text('Take the tour'),
            isDefaultAction: true,
            onPressed: () => setState(() => _step = 0),
          ),
        ],
      ),
    ),
  );
}
```
