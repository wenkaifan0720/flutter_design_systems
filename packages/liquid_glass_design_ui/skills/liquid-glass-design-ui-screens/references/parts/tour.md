# Tour: `GlassTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`GlassTooltip`](tooltip.md) for a hint that is always there.
- [`GlassPopover`](popover.md) for a note about one thing.

## How it is made

`GlassTour(…)`

- `required List<GlassTourStep> steps`: The steps, in order.
- `required int? index`: The step shown; null: no tour.
- `required ValueChanged<int?> onChanged`: Called with the step asked for; null as the tour ends.
- `VoidCallback? onFinish`: Called when Done on the last step ends the tour.
- `VoidCallback? onSkip`: Called when Escape ends the tour before its last step.
- `String? nextLabel`: The label of the button that goes on; "Next" in the user's language when null.
- `String? doneLabel`: The label of the button on the last step; "Done" when null.
- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `double margin = 10`: How far the tip stays away from the sides and from what covers those, such as a notch: 10 points, as on iPhone.
- `GlassPopoverFeel feel = const GlassPopoverFeel()`: How the popover comes and goes.
- `required Widget child`: The screen the tour walks over.

## Its pieces

`GlassKind`: `regular`, `clear`, `sheet`

`GlassPopoverFeel(…)`: How a `GlassPopover` comes and goes: how long after it is asked it sets off, and the spring it moves by then, given by its duration and its bounce.

- `Duration delay = const Duration(milliseconds: 18)`: How long after it is asked to open it sets off.
- `Duration duration = const Duration(milliseconds: 345)`: How long it takes to open, as a spring's duration.
- `double bounce = .2`: How far it swings past its size at rest as it opens, from 0 for not at all.
- `Duration closeDelay = const Duration(milliseconds: 42)`: How long after it is asked to close it sets off.
- `Duration closeDuration = const Duration(milliseconds: 380)`: How long it takes to close, as a spring's duration.
- `double closeBounce = .157`: How much it bounces as it closes.

`GlassScope(…)`: Holds the page that the glass inside it looks through: put one around each screen's content.

- `bool? reduceTransparency`: Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
- `GlassAccent? accent`: The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is.
- `double? tintAmount`: How tinted the glass on it is, from -1 to 1, as Apple's Tint Amount in Settings > Appearance > Liquid Glass: -1 is its clear end, where glass lets more of the page through and frosts it less, 0 its default, and 1 its tinted end, where glass is more opaque and frosted more, so that what is on it stands out more.
- `Widget? child`: What is on it.

Has to be true: `tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)`.

`GlassTourStep(…)`: One step of a `GlassTour`: the part it points at, and what it says about it.

- `required GlobalKey<State<StatefulWidget>> target`: The key of the part.
- `required String title`: What the step is about, in bold; a screen reader hears it with "Step 2 of 3".
- `String? message`: More about it, in the secondary tone.
- `EdgeInsets padding = EdgeInsets.zero`: The room between the part and the tip of the arrow; none, as on iPhone.

Used with it: [`GlassButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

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
```
