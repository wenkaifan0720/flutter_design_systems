# Tour in Adobe Spectrum

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/spectrum.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/spectrum.md) for a note about one thing.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Take a quick tour

The page is dimmed except for the part being explained. Next, Back, Skip and Escape move through the tour.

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

void main() => runApp(
  const SpectrumApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps. Each `SpectrumTourStep` has a title, a text and the key of the widget it explains. Without a key it shows in the middle of the screen.
- `step`: The current step. Null hides the tour.
- `onStepChanged`: Called with the next step, or null when the tour ends.
- `child`: The page the tour explains.
- `onFinish`: Called after the last step.
- `onSkip`: Called when someone skips the tour.

API: [SpectrumTour](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
