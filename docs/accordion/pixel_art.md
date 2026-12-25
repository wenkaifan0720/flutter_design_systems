# Accordion in Pixel

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/pixel_art.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/pixel_art.md) for sections people switch between.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read delivery questions

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      child: PixelAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            PixelDisclosure(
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
  const PixelApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The sections, `PixelDisclosure`s in reading order; each one's `value` makes it a section the accordion keeps.
- `multiple`: Whether several sections may be open at once; false opens one at a time.
- `initiallyExpanded`: The values of the sections open at first.
- `expanded`: The open sections' values, when the caller keeps them.
- `onExpansionChanged`: Called with the open sections' values after a press.
- `collapsible`: Whether the open section of a one-open accordion shuts on its own press.
- `framed`: Whether the sections stand in one frame.

API: [PixelAccordion](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
