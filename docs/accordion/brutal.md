# Accordion in Brutalism

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/brutal.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/brutal.md) for sections people switch between.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Read delivery questions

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

void main() => runApp(
  const BrutalApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The disclosures, from the top, each with a value.
- `multiple`: Whether several can be open.
- `initiallyExpanded`: The values of those that are open at first.
- `expanded`: The values of the open ones; null keeps its own state.
- `onExpansionChanged`: Called with the values of the open ones on a tap.
- `collapsible`: Whether the open one can be closed, so that none is open.

API: [BrutalAccordion](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
