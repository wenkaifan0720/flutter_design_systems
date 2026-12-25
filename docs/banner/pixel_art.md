# Banner in Pixel

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/pixel_art.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/pixel_art.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/pixel_art.md) for the state of one item.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Show a connection change

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (offline) ...[
          const PixelBanner(
            tone: PixelTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const PixelGapY(6),
        ],
        PixelButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `title`: Its headline.
- `message`: The text under it.
- `tone`: What kind of news it is: info, success, warning or danger.
- `icon`: A glyph in place of the tone's own.
- `actions`: Keys under the message.
- `onDismiss`: Shows a close key and is called on its press.

API: [PixelBanner](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
