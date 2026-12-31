# Count badge in Neumorphism

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/neumorphism.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/neumorphism.md) for a figure that matters by itself.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Read messages

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicBadge(unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        NeumorphicButton(
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number.
- `semanticLabel`: What a screen reader reads for it, such as "3 new"; null reads what the badge shows.
- `max`: The largest number that it shows; a larger one becomes this number with a plus sign.
- `child`: What it marks; null shows the badge on its own.
- `style`: The style; it overrides `NeumorphicThemeData.badgeStyle`.

API: [NeumorphicBadge](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
