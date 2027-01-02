# Grouped list: `Win95List`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`Win95ListTile`](list-row.md) for one long list without groups.
- [`Win95Card`](card.md) for content that isn’t a list.
- [`Win95SectionHeader`](section-header.md) for a name above anything else.

## How it is made

`Win95List(…)`

- `required List<Widget> children`: The rows, usually `Win95ListTile`s.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`Win95ListTile`](list-row.md), [`Win95SectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          const Win95SectionHeader(title: Text('Delivery')),
          Win95List(
            semanticLabel: 'Delivery',
            children: [
              Win95ListTile(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                onPressed: () => setState(() => channel = 'Email'),
              ),
              Win95ListTile(
                title: const Text('Post'),
                isSelected: channel == 'Post',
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
