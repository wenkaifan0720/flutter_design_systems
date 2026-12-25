# Count badge in Retro Desktop

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/retro_desktop.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/retro_desktop.md) for a figure that matters by itself.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read messages

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Inbox'),
          const SizedBox(height: 12),
          RetroDesktopBadge(unread, semanticLabel: '$unread unread messages'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
            onPressed: () =>
                setState(() => unread = unread == 0 ? 3 : unread - 1),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The count displayed by this part.
- `semanticLabel`: The visible or accessible name of this part.
- `child`: The widget displayed inside this part.
- `style`: Overrides the component’s themed appearance for this instance.

API: [RetroDesktopBadge](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
