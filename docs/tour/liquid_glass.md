# Tour in Liquid Glass

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/liquid_glass.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md) for a note about one thing.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Take a quick tour

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _add = GlobalKey();
  final _start = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => GlassTour(
    steps: [
      GlassTourStep(
        target: _search,
        title: 'Search',
        message: 'Find any task by its words.',
      ),
      GlassTourStep(
        target: _add,
        title: 'New task',
        message: 'Add a task to the list.',
      ),
      GlassTourStep(
        target: _start,
        title: 'All set',
        message: 'Take the tour again from here.',
      ),
    ],
    index: _step,
    onChanged: (step) => setState(() => _step = step),
    child: Center(
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          GlassButton(
            key: _search,
            onPressed: () {},
            child: const Text('Search'),
          ),
          GlassButton(
            key: _add,
            onPressed: () {},
            child: const Text('New task'),
          ),
          GlassButton(
            key: _start,
            tint: GlassScope.accentOf(context),
            onPressed: () => setState(() => _step = 0),
            child: const Text('Take the tour'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `index`: The step shown; null: no tour.
- `onChanged`: Called with the step asked for; null as the tour ends.
- `onFinish`: Called when Done on the last step ends the tour.
- `onSkip`: Called when Escape ends the tour before its last step.
- `nextLabel`: The label of the button that goes on; "Next" in the user's language when null.
- `doneLabel`: The label of the button on the last step; "Done" when null.
- `child`: The screen the tour walks over.
- `GlassTourStep`: One step of a `GlassTour`: the part it points at, and what it says about it.

API: [GlassTour](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
