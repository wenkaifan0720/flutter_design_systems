# Grouped list: `MacOs9List`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`MacOs9ListTile`](list-row.md) for one long list without groups.
- [`MacOs9Card`](card.md) for content that isn’t a list.
- [`MacOs9SectionHeader`](section-header.md) for a name above anything else.

## How it is made

`MacOs9List(…)`

- `required List<Widget> children`: The rows, usually `MacOs9ListTile`s.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`MacOs9ListTile`](list-row.md), [`MacOs9SectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          const MacOs9SectionHeader(title: Text('Delivery')),
          MacOs9List(
            semanticLabel: 'Delivery',
            children: [
              MacOs9ListTile(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                onPressed: () => setState(() => channel = 'Email'),
              ),
              MacOs9ListTile(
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
