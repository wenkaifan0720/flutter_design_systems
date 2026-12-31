# Tour: `SpectrumTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`SpectrumTooltip`](tooltip.md) for a hint that is always there.
- [`SpectrumPopover`](popover.md) for a note about one thing.

## How it is made

`SpectrumTour(…)`

- `required List<SpectrumTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null when the tour isn't running.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `VoidCallback? onFinish`: Called when the user finishes the last step.
- `VoidCallback? onSkip`: Called when the user skips the rest.
- `required Widget child`: The page.

## Its pieces

`SpectrumTourStep(…)`: A step of a `SpectrumTour`, about one widget of the page.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about; when null, the card is in the middle.
- `required Widget title`: The title.
- `Widget? body`: A text below the title.
- `String? semanticLabel`: What a screen reader says for the step; the texts when null.
- `SpectrumPlacement placement = SpectrumPlacement.bottom`: The side of the widget where the card is, when there is space.
- `bool targetInteractive = false`: Whether the user can use the widget during the step.

Used with it: [`SpectrumButton`](button.md), [`SpectrumButtonVariant`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
  Widget build(BuildContext context) => SpectrumTour(
    steps: [
      SpectrumTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      SpectrumTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const SpectrumTourStep(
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
        SpectrumButton(
          variant: SpectrumButtonVariant.secondary,
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        SpectrumButton(
          variant: SpectrumButtonVariant.secondary,
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        SpectrumButton(
          variant: SpectrumButtonVariant.accent,
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
