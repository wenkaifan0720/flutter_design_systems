# Grouped list in Cupertino (Flutter)

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cupertino.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cupertino.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cupertino.md) for a name above anything else.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Choose a delivery channel

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
        children: [
          CupertinoListSection.insetGrouped(
            header: const Text('Delivery'),
            children: [
              for (final option in ['Email', 'Post'])
                CupertinoListTile(
                  title: Text(option),
                  trailing: channel == option
                      ? const Icon(CupertinoIcons.check_mark)
                      : null,
                  onTap: () => setState(() => channel = option),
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
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ChooseChannel())),
  ),
);
```

## Parameters

- `children`: The rows, usually CupertinoListTile widgets, with dividers between them.
- `header`: A heading above the group.
- `footer`: A note under the group.
- `backgroundColor`: The fill around the group.
- `dividerMargin`: The gap before each divider.

API: [CupertinoListSection](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
