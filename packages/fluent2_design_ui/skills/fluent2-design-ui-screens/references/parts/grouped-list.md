# Grouped list: `Fluent2ListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`Fluent2ListItem`](list-row.md) for one long list without groups.
- [`Fluent2Card`](card.md) for content that isn’t a list.
- [`Fluent2SectionHeader`](section-header.md) for a name above anything else.

## How it is made

`Fluent2ListSection(…)`

- `required Widget title`: The heading.
- `required List<Widget> rows`: The rows, in order.
- `Widget? aside`: A count or a short note after the title.
- `Widget? action`: A button or a link at the end of the title, such as `Fluent2SectionHeader.link`.
- `Widget? selector`: Shown between the heading and the rows, such as tabs.
- `Widget? footer`: A small text below the rows.
- `bool asCard = true`: Whether the rows are on a card.
- `bool dividers = true`: Whether there are lines between the rows.

Used with it: [`Fluent2ListItem`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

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
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              Fluent2ListItem(
                title: Text('Post'),
                selected: channel == 'Post',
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
```
