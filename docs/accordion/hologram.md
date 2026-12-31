# Accordion in Hologram

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/hologram.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hologram.md) for sections people switch between.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read delivery questions

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      child: HologramAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            HologramDisclosure(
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
  const HologramApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `children`: The `HologramDisclosure`s.
- `multiple`: Whether several can be open at once.
- `collapsible`: Whether the last open one can be closed.
- `initiallyExpanded`: The values that are open at first, when `expanded` is null.
- `expanded`: The values that are open, when the app remembers them; null leaves it to the component.
- `framed`: Whether there is a surface behind them.
- `style`: Its style, over `HologramThemeData.accordionStyle`.

API: [HologramAccordion](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramAccordion-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches each heading, and then the controls inside an open answer. With a heading focused, Up and Down arrows move to the previous and next heading and wrap at the ends; Home and End jump to the first and last. Space or Enter opens and closes the focused section.
- **Screen readers.** Each heading reads as a heading with its expanded or collapsed state; an open answer is a region named by its heading. A closed answer is left out of the reading order.
- **Direction and type.** The headings' chevrons move to the left in right-to-left text. At 200% text the headings wrap and the answers grow; nothing is clipped.
