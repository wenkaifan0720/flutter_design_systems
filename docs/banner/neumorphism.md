# Banner in Neumorphism

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/neumorphism.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/neumorphism.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/neumorphism.md) for the state of one item.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Show a connection change

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          const NeumorphicBanner(
            message: Text('Edits will sync when you reconnect.'),
            title: Text('Sync paused'),
          ),
          const SizedBox(height: 12),
        ],
        NeumorphicButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `title`: Heading that names the condition.
- `message`: Explanation of what the connection change means.
- `tone`: Chooses the notice’s visual emphasis.
- `onDismiss`: Handles the notice’s dismiss action.

API: [NeumorphicBanner](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
