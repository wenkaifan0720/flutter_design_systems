# Accordion: `ApplianceAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`ApplianceDisclosure`](disclosure.md) for a single detail.
- [`ApplianceTabBar`](tabs.md) for sections people switch between.

## How it is made

`ApplianceAccordion<T>(…)`

- `required List<Widget> children`: The `ApplianceDisclosure`s, in order, each with a value.
- `Set<T>? expanded`: The values of the open ones; null keeps them inside.
- `Set<T> initiallyExpanded = const {}`: The values of those open at first, when `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open ones after a press.
- `bool multiple = true`: Whether several can be open at once.
- `bool collapsible = true`: Whether the open one can be closed, so that none is open.

Has to be true: `collapsible || !multiple`.

Used with it: [`ApplianceDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery times'},
      children: [
        for (final (title, answer) in _questions)
          ApplianceDisclosure(
            value: title,
            title: Text(title),
            child: Text(answer),
          ),
      ],
    ),
  );
}
```
