# Grouped list: `MinimalListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`MinimalListTile`](list-row.md) for one long list without groups.
- [`MinimalCard`](card.md) for content that isn’t a list.
- [`MinimalSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`MinimalListSection(…)`

- `required List<Widget> children`: The rows.
- `MinimalDividers? dividers`: What stands between the rows, lines or a gap; `MinimalThemeData.dividers` when null.
- `bool gutter = true`: Whether the rows get the side padding of the page or the card.
- `bool inset = false`: Whether it stands in a card.

## Its pieces

`MinimalDividers.rules(…)`: What separates the rows of a `MinimalListSection`: lines (`MinimalDividers.rules`) or only space (`MinimalDividers.none`).

- `EdgeInsetsGeometry indent = EdgeInsets.zero`: How far the lines stay from the sides, when `ruled`.

`MinimalDividers.none(…)`: No lines, and `gap` between the rows. Also takes `double gap = 0`. Without `indent`. Has to be true: `gap >= 0`.

Used with it: [`MinimalListTile`](list-row.md), [`MinimalSectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MinimalSectionHeader('Delivery'),
              const SizedBox(height: 12),
              MinimalListSection(
                inset: true,
                children: [
                  MinimalListTile(
                    title: Text('Email'),
                    selected: channel == 'Email',
                    onTap: () => setState(() => channel = 'Email'),
                  ),
                  MinimalListTile(
                    title: Text('Post'),
                    selected: channel == 'Post',
                    onTap: () => setState(() => channel = 'Post'),
                  ),
                ],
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
