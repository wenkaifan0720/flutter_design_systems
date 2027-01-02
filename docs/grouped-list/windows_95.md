# Grouped list in Windows 95

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/windows_95.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/windows_95.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/windows_95.md) for a name above anything else.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a delivery channel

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

void main() => runApp(
  const Win95App(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `Win95ListTile`s.
- `semanticLabel`: The name for a screen reader.

API: [Win95List](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95List-class.html)

## Parameters of Win95ListTile

- `title`: The title.
- `description`: A second line below the title.
- `leading`: Something before the title, such as an icon or a picture of a person.
- `trailing`: Something at the end, such as a text or a button.
- `onPressed`: Called when pressed; null for a row that only shows something.
- `onLongPress`: Called on a long press.
- `isSelected`: Whether it is selected.
- `onSelectedChanged`: Called with the new value of the checkbox; null shows no checkbox.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; the texts when null.

API: [Win95ListTile](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95ListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
