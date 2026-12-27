# Accordion in Nothing OS

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/nothing.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md) for sections people switch between.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Read delivery questions

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      child: NothingAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            NothingDisclosure(
              value: title,
              title: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The sections. Each is a `NothingDisclosure` with its own `value`.
- `expanded`: The values of the open sections, when your code keeps them. Null lets the accordion keep them.
- `initiallyExpanded`: The sections that are open at first.
- `onExpansionChanged`: Called with the values of the open sections after a press.
- `multiple`: Whether several sections can be open at once.
- `collapsible`: Whether the last open section can be closed.
- `framed`: Whether the rows stand on cards. Without them a thin line stands between two rows.

API: [NothingAccordion](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
