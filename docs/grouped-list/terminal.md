# Grouped list in Terminal

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/terminal.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/terminal.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/terminal.md) for a name above anything else.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Choose a delivery channel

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

void main() => runApp(
  const TermApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `title`: The title, in the top of the frame.
- `children`: The rows, for `TermPane.list`.
- `footer`: A text in the bottom of the frame.

API: [TermPane](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermPane-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
