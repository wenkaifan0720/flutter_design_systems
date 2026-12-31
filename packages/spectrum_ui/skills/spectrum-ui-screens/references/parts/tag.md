# Tag: `SpectrumBadge`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`SpectrumNotificationBadge`](badge.md) for a number.
- [`SpectrumTag`](chips.md) for a filter people press.
- [`SpectrumInlineAlert`](banner.md) for a state of the whole page.

## How it is made

`SpectrumBadge(…)`

- `required Widget child`: The label.
- `Widget? icon`: An icon before the label.
- `SpectrumTone tone = SpectrumTone.neutral`: The status, which sets the colour.
- `SpectrumHue? hue`: A colour for a category, instead of `tone`.
- `SpectrumBadgeFill fillStyle = SpectrumBadgeFill.bold`: How it shows its colour.
- `SpectrumSize size = SpectrumSize.s`: The size.

## Its pieces

`SpectrumBadgeFill`: `bold`, `subtle`, `outline`

`SpectrumHue`: `blue`, `brown`, `celery`, `chartreuse`, `cinnamon`, `cyan`, `fuchsia`, `green`, `indigo`, `magenta`, `orange`, `pink`, `purple`, `red`, `seafoam`, `silver`, `turquoise`, `yellow`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumTone`: `neutral`, `informative`, `positive`, `notice`, `negative`

Used with it: [`SpectrumButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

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
```
