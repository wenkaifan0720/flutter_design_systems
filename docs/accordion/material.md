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

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
