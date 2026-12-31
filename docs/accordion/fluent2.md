# Accordion in Fluent

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/fluent2.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md) for sections people switch between.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read delivery questions

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    child: Fluent2Accordion(
      initiallyExpanded: const {'Delivery times'},
      items: [
        for (final (title, answer) in _questions)
          Fluent2AccordionItem(value: title, title: title, child: Text(answer)),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `items`: The sections, in order.
- `initiallyExpanded`: The values of the sections that are open at first, without `expanded`.
- `multiple`: Whether several sections can be open at once.
- `collapsible`: Whether the last open section can be closed too.
- `expanded`: The values of the open sections; when null, the accordion remembers them itself.
- `onExpansionChanged`: Called with the value of the pressed section and whether it is now open.
- `headingLevel`: The heading level of the titles for a screen reader, from 1 to 6; none when null.

API: [Fluent2Accordion](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Accordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
