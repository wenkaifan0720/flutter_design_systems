# Accordion in Adobe Spectrum

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/spectrum.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/spectrum.md) for sections people switch between.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read delivery questions

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

class ReadQuestions extends StatelessWidget {
  const ReadQuestions({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: SpectrumAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            SpectrumDisclosure(
              value: title,
              title: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The disclosures.
- `expanded`: The values of the open ones; when null, it keeps them itself.
- `initiallyExpanded`: The values of those that are open at first, when `expanded` is null.
- `onExpansionChanged`: Called with the values that should be open when a title is pressed.
- `multiple`: Whether several can be open.
- `collapsible`: Whether the last open one can be closed.

API: [SpectrumAccordion](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
