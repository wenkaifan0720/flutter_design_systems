# Banner in WeUI

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/weui.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/weui.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/weui.md) for the state of one item.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Show a connection change

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          const WeBanner(
            tone: WeTone.warning,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        WeButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `message`: The message.
- `title`: The title.
- `tone`: The kind, which sets the icon and the colours.
- `icon`: The icon, instead of that of the `tone`.
- `actions`: The buttons below the text.
- `onDismiss`: Called when its close button is pressed; null shows no button.
- `strong`: Whether the background has the full colour, for something urgent.

API: [WeBanner](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** A banner doesn’t take the focus as it appears. Its buttons are Tab stops, in reading order.
- **Screen readers.** Most design systems read a banner out as it appears, its heading first. Say in the heading what happened: colour alone doesn’t.
- **Direction and type.** The words follow the reading direction and take as many lines as they need.
