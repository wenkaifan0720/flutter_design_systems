# Accordion: `CyberdeckAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`CyberdeckDisclosure`](disclosure.md) for a single detail.
- [`CyberdeckTabBar`](tabs.md) for sections people switch between.

## How it is made

`CyberdeckAccordion<T>(…)`

- `required List<Widget> children`: The sections, each with a value.
- `Set<T>? expanded`: The open sections, if you keep the state yourself; null lets it keep its own.
- `Set<T> initiallyExpanded = const {}`: The sections that are open at first, if you don't give `expanded`.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the open sections when one opens or closes.
- `bool multiple = true`: Whether several can be open at once.
- `bool collapsible = true`: Whether the open one can be closed, where only one can be open.

Has to be true: `collapsible || !multiple`.

Used with it: [`CyberdeckDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    child: CyberdeckAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery times'},
      children: [
        for (final (title, answer) in _questions)
          CyberdeckDisclosure(
            value: title,
            title: Text(title),
            child: Text(answer),
          ),
      ],
    ),
  );
}
```
