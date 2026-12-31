# Accordion in Appliance

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/appliance.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/appliance.md) for sections people switch between.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Read delivery questions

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

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The `ApplianceDisclosure`s, in order, each with a value.
- `multiple`: Whether several can be open at once.
- `initiallyExpanded`: The values of those open at first, when `expanded` is null.
- `expanded`: The values of the open ones; null keeps them inside.
- `onExpansionChanged`: Called with the values of the open ones after a press.
- `collapsible`: Whether the open one can be closed, so that none is open.

API: [ApplianceAccordion](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
