# Tag in Adobe Spectrum

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/spectrum.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/spectrum.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/spectrum.md) for a state of the whole page.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Label a draft

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});
  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpectrumBadge(
          tone: published ? SpectrumTone.positive : SpectrumTone.neutral,
          child: Text(published ? 'Published' : 'Draft'),
        ),
        const SizedBox(height: 12),
        SpectrumButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `child`: The word, usually a `Text`.
- `tone`: What kind of message it is: neutral, informative, positive, notice or negative.
- `hue`: One of Spectrum’s colours instead of the tone’s, for a label that is only a kind.
- `fillStyle`: Filled, pale, or with an outline.
- `icon`: An icon before the word.
- `size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.

API: [SpectrumBadge](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
