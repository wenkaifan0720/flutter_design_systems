# Accordion: `GlossAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`GlossDisclosure`](disclosure.md) for a single detail.
- [`GlossTabBar`](tabs.md) for sections people switch between.

## How it is made

`GlossAccordion<T>(…)`

- `required List<GlossDisclosure> children`: The disclosures, each with a value.
- `Set<T>? expanded`: The values of the open ones; null keeps them inside, from `initiallyExpanded`.
- `Set<T> initiallyExpanded = const {}`: The values of those open at first.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open ones.
- `bool multiple = true`: Whether several can be open.
- `bool collapsible = true`: Whether the last open one can be closed.

Has to be true: `collapsible || !multiple`.

Used with it: [`GlossDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery times'},
      children: [
        for (final (title, answer) in _questions)
          GlossDisclosure(
            value: title,
            title: Text(title),
            child: Text(answer),
          ),
      ],
    ),
  );
}
```
