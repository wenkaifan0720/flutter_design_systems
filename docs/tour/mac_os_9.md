# Tour in Mac OS 9

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/mac_os_9.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/mac_os_9.md) for a note about one thing.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Take a quick tour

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

void main() => runApp(
  const MacOs9App(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `step`: The step that shows, or null while there is no tour.
- `onStepChanged`: Called with the next step, or with null at the end.
- `onFinish`: Called when the user has seen the last step.
- `onSkip`: Called when the user closes the window before the last step.
- `width`: The width of a step's window.
- `child`: The screen.

API: [MacOs9Tour](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Tour-class.html)

## Parameters of MacOs9TourStep

- `target`: The key of the widget that the step is about.
- `title`: What the step is about, in the title of its window.
- `body`: What there is to know about it.
- `semanticLabel`: What a screen reader calls the step.
- `targetInteractive`: Whether the user can press `target` during the step.

API: [MacOs9TourStep](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TourStep-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the card, to Next, and Tab stays inside. Escape ends the tour, and the focus goes back to where it was.
- **Screen readers.** Each step is read with its title and its place, such as "Search, Step 1 of 3". What is behind the card isn’t read until the tour ends.
- **Direction and type.** The card takes the side of its target that has room, and grows with larger text.
