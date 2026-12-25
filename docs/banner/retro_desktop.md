# Banner in Retro Desktop

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/retro_desktop.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/retro_desktop.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/retro_desktop.md) for the state of one item.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Show a connection change

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ShowConnectionStatus extends StatefulWidget {
  const ShowConnectionStatus({super.key});
  @override
  State<ShowConnectionStatus> createState() => _ShowConnectionStatusState();
}

class _ShowConnectionStatusState extends State<ShowConnectionStatus> {
  bool offline = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (offline) ...[
            const RetroDesktopBanner(
              title: Text('Sync paused'),
              message: Text('Edits will sync when you reconnect.'),
            ),
            const SizedBox(height: 12),
          ],
          RetroDesktopButton(
            Text(offline ? 'Reconnect' : 'Go offline'),
            onPressed: () => setState(() => offline = !offline),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `title`: Heading that names the condition.
- `message`: Explanation of what the connection change means.
- `tone`: Chooses the notice’s visual emphasis.
- `onDismissed`: Handles the notice’s dismiss action.

API: [RetroDesktopBanner](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
