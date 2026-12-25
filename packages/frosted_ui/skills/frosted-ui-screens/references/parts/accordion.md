# Accordion: `FrostedAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`FrostedDisclosure`](disclosure.md) for a single detail.
- [`FrostedTabBar`](tabs.md) for sections people switch between.

## How it is made

`FrostedAccordion<T>(…)`

- `required List<Widget> children`: The sections, `FrostedDisclosure`s each with a `value`, in reading order.
- `Set<T>? expanded`: The open sections' values, when the caller keeps them.
- `Set<T> initiallyExpanded = const {}`: The values of the sections open at first.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the open sections' values after a press.
- `bool multiple = true`: Whether more than one section may stand open; false here.
- `bool collapsible = true`: Whether the open section may be shut again.

Used with it: [`FrostedDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the look keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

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
