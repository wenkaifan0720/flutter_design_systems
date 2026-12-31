# Grouped list: `AntList`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`AntListItem`](list-row.md) for one long list without groups.
- [`AntCard`](card.md) for content that isn’t a list.
- [`AntDivider`](section-header.md) for a name above anything else.

## How it is made

`AntList(…)`

- `Widget? header`: What is above the rows, such as a title.
- `Widget? footer`: What is below the rows.
- `bool bordered = false`: Whether it has a border on a desktop.
- `bool inset = false`: Whether it is a card with space around it on a phone.
- `bool split = true`: Whether a line is between two rows.
- `AntSize size = AntSize.middle`: The size of the rows on a desktop.
- `String? semanticLabel`: The name for a screen reader.
- `required List<Widget> children`: The rows, usually `AntListItem`s.

## Its pieces

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntListItem`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntList(
            bordered: true,
            header: const Text('Delivery'),
            children: [
              AntListItem(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                arrow: false,
                onPressed: () => setState(() => channel = 'Email'),
              ),
              AntListItem(
                title: const Text('Post'),
                isSelected: channel == 'Post',
                arrow: false,
                onPressed: () => setState(() => channel = 'Post'),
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
