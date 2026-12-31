# Accordion: `BrutalAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`BrutalDisclosure`](disclosure.md) for a single detail.
- [`BrutalTabBar`](tabs.md) for sections people switch between.

## How it is made

`BrutalAccordion<T>(…)`

- `required List<BrutalDisclosure> children`: The disclosures, from the top, each with a value.
- `Set<T>? expanded`: The values of the open ones; null keeps its own state.
- `Set<T> initiallyExpanded = const {}`: The values of those that are open at first.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open ones on a tap.
- `bool multiple = true`: Whether several can be open.
- `bool collapsible = true`: Whether the open one can be closed, so that none is open.

Has to be true: `collapsible || !multiple`.

Used with it: [`BrutalDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
    child: BrutalAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery times'},
      children: [
        for (final (title, answer) in _questions)
          BrutalDisclosure(
            value: title,
            title: Text(title),
            child: Text(answer),
          ),
      ],
    ),
  );
}
```
