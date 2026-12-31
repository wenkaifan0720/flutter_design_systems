# Accordion in Gloss

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/gloss.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/gloss.md) for sections people switch between.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Read delivery questions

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

void main() => runApp(
  const GlossApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The disclosures, each with a value.
- `multiple`: Whether several can be open.
- `initiallyExpanded`: The values of those open at first.
- `expanded`: The values of the open ones; null keeps them inside, from `initiallyExpanded`.
- `onExpansionChanged`: Called with the values of the open ones.
- `collapsible`: Whether the last open one can be closed.

API: [GlossAccordion](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
