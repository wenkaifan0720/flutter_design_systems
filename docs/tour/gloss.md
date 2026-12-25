# Tour in Gloss

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/gloss.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/gloss.md) for a note about one thing.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Take a quick tour

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
  Widget build(BuildContext context) => GlossTour(
    steps: [
      GlossTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      GlossTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const GlossTourStep(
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
            GlossButton(key: _search, onPressed: () {}, child: Text('Search')),
            GlossButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        GlossButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps in order, each a GlossTourStep: the key of the part it points at (none: a card in the middle of the screen, as the last word here), its title and its words, and a picture over the title if it has one.
- `step, onStepChanged`: The step shown, held by the page: null for no tour. Next, Back, Skip and Escape call onStepChanged with the step to show, null when the tour ends.
- `onFinish, onSkip`: Called when Done ends the tour on its last step, and when Skip or Escape ends it early.
- `GlossTourStep.side`: The side of the part the card stands on: below by default. It flips to the other side when that one lacks room.
- `GlossTourStep.targetInteractive`: Whether the part takes taps through the spotlight: off here, so a tap on the dim does nothing.
- `(look)`: The popover's porcelain panel beside the part, lifted out of the page's scrim in a spotlight with the panel's corners: the step's place in the quiet caption, its title and words, and Skip as a text key, Back as a pearl key and Next or Done as a jade gel key, which takes the first focus and shows the jade glaze.

API: [GlossTour](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
