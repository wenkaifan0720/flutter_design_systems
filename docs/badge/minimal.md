# Count badge in Minimal

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/minimal.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/minimal.md) for a figure that matters by itself.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Read messages

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalBadge(
          count: unread,
          semanticLabel: '$unread unread messages',
          child: const Icon(LucideIcons.mail),
        ),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number; null shows a dot.
- `child`: What it stands on; null shows only the badge.
- `max`: The largest number; above it the badge says "99+".
- `tone`: What it means, which gives it its colour.
- `semanticLabel`: What a screen reader reads, such as "3 unread".
- `style`: Its style, over `MinimalComponentThemes.badge`.

API: [MinimalBadge](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
