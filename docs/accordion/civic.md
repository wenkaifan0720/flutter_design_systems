# Accordion in Civic

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/civic.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/civic.md) for sections people switch between.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read delivery questions

Civic keeps every section a reader opens, as GOV.UK's accordion does, and adds Show all sections over them; the arrows move between the section headings, not to Show all sections.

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

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
