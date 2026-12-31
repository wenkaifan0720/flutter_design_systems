# Tour in Terminal

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/terminal.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/terminal.md) for a note about one thing.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Take a quick tour

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
  Widget build(BuildContext context) => TermTour(
    steps: [
      TermTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      TermTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const TermTourStep(
        title: 'All set',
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
        TermButton(key: _search, label: const Text('Search'), onPressed: () {}),
        TermButton(key: _add, label: const Text('New task'), onPressed: () {}),
        TermButton.filled(
          label: const Text('Take the tour'),
          onPressed: () => setState(() => _step = 0),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps.
- `step`: The current step; null shows no tour.
- `onStepChanged`: Called with the next step, or with null at the end.
- `onFinish`: Called when "Done" is pressed on the last step, before `onStepChanged`.
- `onSkip`: Called when the tour is skipped, before `onStepChanged`.
- `width`: The greatest width of the card.

API: [TermTour](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermTour-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the card, to Next, and Tab stays inside. Escape ends the tour, and the focus goes back to where it was.
- **Screen readers.** Each step is read with its title and its place, such as "Search, Step 1 of 3". What is behind the card isn’t read until the tour ends.
- **Direction and type.** The card takes the side of its target that has room, and grows with larger text.
