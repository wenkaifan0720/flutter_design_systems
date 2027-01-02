# Accordion: `MacOs9Accordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`MacOs9Disclosure`](disclosure.md) for a single detail.
- [`MacOs9Tabs`](tabs.md) for sections people switch between.

## How it is made

`MacOs9Accordion<T>(…)`

- `required List<Widget> children`: The sections, most often `MacOs9Disclosure`s with a `MacOs9Disclosure.value` each.
- `bool multiple = true`: Whether several can be open.
- `bool collapsible = true`: Whether the last open one can be closed.
- `Set<T>? expanded`: The values of the open ones, for an app that keeps them itself.
- `Set<T> initiallyExpanded = const {}`: The values of those that are open at first.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open ones when they change.

Used with it: [`MacOs9Disclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      child: MacOs9Accordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            MacOs9Disclosure(
              value: title,
              label: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}
```
