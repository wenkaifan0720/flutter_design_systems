# Grouped list: `RetroDesktopListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`RetroDesktopListTile`](list-row.md) for one long list without groups.
- [`RetroDesktopCard`](card.md) for content that isn’t a list.
- [`RetroDesktopSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`RetroDesktopListSection(…)`

- `Widget? title`: The title above the panel.
- `Widget? footer`: The text below the panel.
- `required List<Widget> children`: The rows.

Used with it: [`RetroDesktopListTile`](list-row.md), [`RetroDesktopSurface`](page.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopListSection(
              title: Text('Delivery'),
              children: [
                for (final name in ['Email', 'Post'])
                  RetroDesktopListTile(
                    title: Text(name),
                    selected: channel == name,
                    isFirst: name == 'Email',
                    onPressed: () => setState(() => channel = name),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Deliver by $channel'),
          ],
        ),
      ),
    ),
  );
}
```
