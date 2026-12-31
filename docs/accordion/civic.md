# Accordion in Civic

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/civic.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/civic.md) for sections people switch between.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read delivery questions

Civic keeps open every section that was opened, and has a Show all sections button above them. The arrow keys move between the headings, not to that button.

```dart
import 'package:civic_ui/civic_ui.dart';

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
      child: CivicAccordion(
        initiallyExpanded: const {0},
        sections: [
          for (final (title, answer) in _questions)
            CivicAccordionSection(title: title, child: Text(answer)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `sections`: The sections, in order.
- `initiallyExpanded`: The sections that are open at first, when `expanded` is null.
- `expanded`: The indexes of the open sections; when null, the accordion keeps them itself.
- `onExpandedChanged`: Called with the indexes of the open sections when one opens or closes.
- `headingLevel`: The level of the titles as headings for a screen reader, from 1 to 6; null gives them no level.

API: [CivicAccordion](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
