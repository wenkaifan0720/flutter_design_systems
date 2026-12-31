# Accordion: `Fluent2Accordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`Fluent2TabList`](tabs.md) for sections people switch between.

## How it is made

With the constructors and parameters on the page [Disclosure](disclosure.md): it is the same component.

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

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
```
