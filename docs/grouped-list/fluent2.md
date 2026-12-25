# Grouped list in Fluent 2

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/fluent2.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/fluent2.md) for a name above anything else.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose a delivery channel

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});
  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fluent2ListSection(
            title: Text('Delivery'),
            rows: [
              Fluent2ListItem(
                title: Text('Email'),
                onTap: () => setState(() => channel = 'Email'),
              ),
              Fluent2ListItem(
                title: Text('Post'),
                onTap: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `title`: The section's heading.
- `rows`: The rows (Fluent2ListItems), all of one kind.
- `aside`: A count or a note after the title.
- `action`: The head's act (a Fluent2SectionHeader.link).
- `selector`: What picks the set of rows shown (tabs), under the head.
- `footer`: A quiet line under the rows.
- `asCard`: Whether the rows sit on a card.
- `dividers`: Whether a hairline shows between rows.

API: [Fluent2ListSection](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2ListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
