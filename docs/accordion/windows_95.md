# Accordion in Windows 95

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/windows_95.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/windows_95.md) for sections people switch between.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Read delivery questions

With `multiple: false`, opening one closes the others.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      child: Win95Accordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            Win95Disclosure(
              value: title,
              label: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The sections, most often `Win95Disclosure`s with a `Win95Disclosure.value` each.
- `multiple`: Whether several can be open.
- `collapsible`: Whether the last open one can be closed.
- `expanded`: The values of the open ones, for an app that keeps them itself.
- `initiallyExpanded`: The values of those that are open at first.
- `onExpansionChanged`: Called with the values of the open ones when they change.

API: [Win95Accordion](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Accordion-class.html)

## Parameters of Win95Disclosure

- `label`: The label, usually a `Text`.
- `value`: What stands for it in a `Win95Accordion`.
- `isExpanded`: Whether `child` shows; null lets it keep that itself, from `initiallyExpanded` on.
- `initiallyExpanded`: Whether `child` shows at first, when `isExpanded` is null.
- `onChanged`: Called when the user shows or hides `child`.
- `child`: What it shows and hides.

API: [Win95Disclosure](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Disclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
