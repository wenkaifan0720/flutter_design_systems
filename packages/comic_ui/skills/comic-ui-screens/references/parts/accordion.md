# Accordion: `ComicAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`ComicDisclosure`](disclosure.md) for a single detail.
- [`ComicTabBar`](tabs.md) for sections people switch between.

## How it is made

`ComicAccordion<T>(…)`

- `required List<Widget> children`: The disclosures, each with a value.
- `Set<T>? expanded`: The values of the open sections; null keeps them inside, starting with `initiallyExpanded`.
- `Set<T> initiallyExpanded = const {}`: The values of the sections that are open at first, when `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open sections when one opens or closes.
- `bool multiple = true`: Whether several sections can be open at once.
- `bool collapsible = true`: Whether the last open section can be closed.

Has to be true: `collapsible || !multiple`.

Used with it: [`ComicDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: ComicAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery times'},
      children: [
        for (final (title, answer) in _questions)
          ComicDisclosure(
            value: title,
            title: Text(title),
            child: Text(answer),
          ),
      ],
    ),
  );
}
```
