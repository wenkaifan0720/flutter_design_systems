# Accordion: `FrostedAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`FrostedDisclosure`](disclosure.md) for a single detail.
- [`FrostedTabBar`](tabs.md) for sections people switch between.

## How it is made

`FrostedAccordion<T>(…)`

- `required List<Widget> children`: The `FrostedDisclosure`s, each with a value.
- `Set<T>? expanded`: The values that are open, when your app keeps them.
- `Set<T> initiallyExpanded = const {}`: The values that are open at first, when your app doesn't keep them.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the open values after a press.
- `bool multiple = true`: Whether several can be open.
- `bool collapsible = true`: Whether the open one can be closed.

Has to be true: `collapsible || !multiple`.

Used with it: [`FrostedDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    child: FrostedAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery times'},
      children: [
        for (final (title, answer) in _questions)
          FrostedDisclosure(
            value: title,
            title: Text(title),
            child: Text(answer),
          ),
      ],
    ),
  );
}
```
