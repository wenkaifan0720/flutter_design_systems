# Accordion in Material (Flutter)

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/material.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md) for sections people switch between.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Read delivery questions

```dart
import 'package:material_ui/material_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

class ReadQuestions extends StatelessWidget {
  const ReadQuestions({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 440,
    child: SingleChildScrollView(
      child: ExpansionPanelList.radio(
        initialOpenPanelValue: 'Delivery times',
        children: [
          for (final (title, answer) in _questions)
            ExpansionPanelRadio(
              value: title,
              canTapOnHeader: true,
              headerBuilder: (context, isExpanded) =>
                  ListTile(title: Text(title)),
              body: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(answer),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ReadQuestions())),
  ),
);
```

## Parameters

- `children`: The sections, as `ExpansionPanelRadio`s in reading order.
- `initialOpenPanelValue`: The value of the section that starts open.
- `expansionCallback`: Called with a section's index and whether it is opening.
- `expandedHeaderPadding`: The space round an open section's header.

API: [ExpansionPanelList.radio](https://pub.dev/documentation/material_ui/latest/material_ui/ExpansionPanelList/ExpansionPanelList.radio.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
