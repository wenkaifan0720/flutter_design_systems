# Banner in HyperOS

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/hyper.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/hyper.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hyper.md) for the state of one item.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Show a connection change

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          const HyperBanner(
            tone: HyperTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        HyperButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `message`: The text of the banner.
- `title`: A heading above the text.
- `tone`: The kind of message: neutral, success, warning or danger. It sets the icon and its colour, and the ground is tinted with it.
- `icon`: An icon to show instead of the tone's own.
- `actions`: Buttons under the text.
- `onDismiss`: Called when the close button is pressed. Null hides the button.
- `style`: The background, the text style, the icon, the corners and the padding of the banner.

API: [HyperBanner](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
