# Grouped list in Retro Desktop

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/retro_desktop.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/retro_desktop.md) for a name above anything else.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a delivery channel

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `title`: The heading displayed above the content.
- `footer`: Optional content below the main items.
- `style`: Overrides the component’s themed appearance for this instance.
- `children`: The child widgets in reading order.

API: [RetroDesktopListSection](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
