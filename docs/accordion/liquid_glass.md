# Accordion in Liquid Glass

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [Disclosure](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/liquid_glass.md) for a single detail.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for sections people switch between.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read delivery questions

Liquid Glass has no accordion. The example is a section of disclosure rows, each with an `ExpansibleController`, and keeps one open at a time.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

// One answer open at a time: opening one shuts the others.
class ReadQuestions extends StatefulWidget {
  const ReadQuestions({super.key});

  @override
  State<ReadQuestions> createState() => _ReadQuestionsState();
}

class _ReadQuestionsState extends State<ReadQuestions> {
  final _open = [for (final _ in _questions) ExpansibleController()];

  @override
  void initState() {
    super.initState();
    _open.first.expand();
  }

  @override
  void dispose() {
    for (final controller in _open) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 300,
      child: GlassList(
        children: [
          GlassListSection(
            children: [
              for (final (i, (title, answer)) in _questions.indexed)
                GlassDisclosure(
                  controller: _open[i],
                  title: Text(title),
                  onExpansionChanged: (open) {
                    if (!open) return;
                    for (final other in _open) {
                      if (other != _open[i]) other.collapse();
                    }
                  },
                  children: [GlassListRow(title: Text(answer))],
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadQuestions()),
  ),
);
```

## Parameters

- `title`: What it holds.
- `children`: The rows that show while it is open.
- `controller`: Opens and shuts it from outside.
- `initiallyExpanded`: Whether it starts open, while `controller` is null.
- `onExpansionChanged`: Called with the new state when a person opens or shuts it.
- `enabled`: Whether it can be used.
- `GlassListSection`: A group of rows on a card of the page, as iOS's inset grouped list draws a section: a header above the card, words under it.

API: [GlassDisclosure](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes from heading to heading, and through the controls in an open answer. Up and Down go from heading to heading too, Home and End to the first and the last. Enter or Space opens and closes one.
- **Screen readers.** Each heading is read with whether it is open. A closed answer isn’t read.
- **Direction and type.** In right-to-left text the arrow of a heading is at the left. Long headings wrap.
