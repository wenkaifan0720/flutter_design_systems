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

- `title`: The title.
- `message`: The text below the title.
- `tone`: Which icon it has.
- `onDismissed`: Called when the close button is pressed; null shows no such button.

API: [RetroDesktopBanner](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** A banner doesn’t take the focus as it appears. Its buttons are Tab stops, in reading order.
- **Screen readers.** Most design systems read a banner out as it appears, its heading first. Say in the heading what happened: colour alone doesn’t.
- **Direction and type.** The words follow the reading direction and take as many lines as they need.
