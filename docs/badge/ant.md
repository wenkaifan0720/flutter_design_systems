# Count badge in Ant Design

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/ant.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/ant.md) for a figure that matters by itself.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read messages

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 8),
        AntBadge(count: unread, semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number.
- `overflowCount`: The highest number shown; for more, a plus follows it.
- `showZero`: Whether 0 is shown.
- `child`: The widget with the badge on its corner.
- `hue`: The colour, instead of red or that of `status`.
- `size`: The size of the number on a desktop: 14 high for `AntSize.small`, else 20.
- `semanticLabel`: The name for a screen reader, instead of the number.

API: [AntBadge](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge-class.html)

## Parameters of AntBadge.dot

- `shows`: Whether the dot is shown.
- `child`: The widget with the badge on its corner.

API: [AntBadge.dot](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge/dot.html)

## Parameters of AntBadge.status

- `status`: The status, for a dot with a label.
- `label`: The label beside the dot.

API: [AntBadge.status](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBadge/status.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
