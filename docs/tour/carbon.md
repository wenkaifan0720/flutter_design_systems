# Tour in IBM Carbon

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/carbon.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md) for a note about one thing.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Take a quick tour

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
  Widget build(BuildContext context) => CarbonTour(
    steps: [
      CarbonTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      CarbonTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const CarbonTourStep(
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
            CarbonButton(key: _search, onPressed: () {}, child: Text('Search')),
            CarbonButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        CarbonButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps in order, each a CarbonTourStep: the key of the part it points at (none: a card in the middle of the screen, as the last word here), its title and its words, and a picture over the title if it has one.
- `step, onStepChanged`: The step shown, held by the page: null for no tour. Next, Back, Skip and Escape call onStepChanged with the step to show, null when the tour ends.
- `onFinish, onSkip`: Called when Done ends the tour on its last step, and when Skip or Escape ends it early.
- `CarbonTourStep.side`: The side of the part the card stands on: below by default. It flips to the other side when that one lacks room.
- `CarbonTourStep.targetInteractive`: Whether the part takes taps through the spotlight: off here, so a tap on the dim does nothing.
- `(look)`: The popover's plane (`layer-01`, its 2 px corners and drop shadow) beside the part, the part cut out of Carbon's `overlay` in a square spotlight: the step's place in `label-01`, its title in `heading-compact-02` and its words in `body-01`, and Skip, Back and Next or Done as small ghost, secondary and primary buttons; Next takes the first focus and draws Carbon's focus border.

API: [CarbonTour](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
