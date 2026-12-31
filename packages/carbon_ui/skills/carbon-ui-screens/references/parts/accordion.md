# Accordion: `CarbonAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`CarbonDisclosure`](disclosure.md) for a single detail.
- [`CarbonTabBar`](tabs.md) for sections people switch between.

## How it is made

`CarbonAccordion(…)`

- `required List<Widget> children`: The rows, usually `CarbonDisclosure`s.
- `Set<Object?>? expanded`: The values of the open rows; null keeps them inside, starting with `initiallyExpanded`.
- `Set<Object?> initiallyExpanded = const {}`: The values of the rows that are open at first, when `expanded` is null.
- `ValueChanged<Set<Object?>>? onExpansionChanged`: Called with the values of the open rows when one opens or closes.
- `bool multiple = true`: Whether several rows can be open at once.
- `bool collapsible = true`: Whether the open row can be closed when `multiple` is false.

Has to be true: `multiple || (expanded?.length ?? initiallyExpanded.length) <= 1`.

Used with it: [`CarbonDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      child: CarbonAccordion(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            CarbonDisclosure(
              value: title,
              title: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}
```
