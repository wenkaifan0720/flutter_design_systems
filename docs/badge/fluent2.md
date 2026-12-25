# Count badge in Fluent 2

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/fluent2.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/fluent2.md) for a figure that matters by itself.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read messages

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        const SizedBox(height: 12),
        Fluent2Badge(unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: What it counts.
- `semanticLabel`: Names what the badge counts for a screen reader.
- `child`: Supplies the content inside the component.
- `overflowCount`: The largest count shown before it reads N+.
- `showZero`: Draw a zero count instead of nothing.
- `color`: Fluent's color.
- `appearance`: Selects the component’s visual treatment.
- `size`: Selects the size of the component.
- `shape`: Chooses the outline of the component.

API: [Fluent2Badge](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Badge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
