# Grouped list: `TermPane`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`TermListTile`](list-row.md) for one long list without groups.
- [`TermSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`TermPane(…)`

- `Widget? title`: The title, in the top of the frame.
- `Widget? trailing`: A second text at the end of the top, such as a number.
- `Color? trailingColor`: The colour of `trailing`; null takes that of secondary text.
- `Widget? footer`: A text in the bottom of the frame.
- `bool? focused`: Whether the line is double; null makes it so while something inside has the focus.
- `bool raised = false`: Whether it has the background of something over the page, such as a menu.
- `EdgeInsetsGeometry? padding`: The space inside the frame; null takes that of the style, or else one cell at each side.
- `required Widget child`: What is inside.

`TermPane.list(…)`: A frame around rows, such as `TermListTile`s, without padding. Also takes `required List<Widget> children`. Without `padding`, `child`.

Used with it: [`TermListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermPane.list(
            title: Text('Delivery'),
            children: [
              for (final name in ['Email', 'Post'])
                TermListTile(
                  title: Text(name),
                  selected: channel == name,
                  onTap: () => setState(() => channel = name),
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
