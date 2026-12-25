# Tour in Retro Desktop

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/retro_desktop.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/retro_desktop.md) for a note about one thing.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Take a quick tour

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, `RetroDesktopTourStep`s in order: each a `target` (a GlobalKey on the part it points at; none for a card of its own), a `title`, a `description` and a `side`.
- `step`: The step showing, or null while the tour is off.
- `onStepChanged`: Called with the next step, or null when the tour ends.
- `onFinish, onSkip`: Called when Done finishes the tour, or Skip or Escape ends it.
- `width`: The card's greatest width.
- `card`: A raised window panel, Next the default button with its heavy ring.

API: [RetroDesktopTour](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
