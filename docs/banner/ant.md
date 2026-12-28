# Banner in Ant Design

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/ant.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/ant.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/ant.md) for the state of one item.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Show a connection change

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          const AntAlert(
            status: AntStatus.warning,
            title: Text('Sync paused'),
            description: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        AntButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `title`: What it says.
- `description`: More about it, under the `title`.
- `status`: What its colour and its sign say; `AntStatus.processing` is only something to know, blue.
- `showIcon`: Whether a sign stands before it.
- `icon`: A sign of its own, in place of the status's.
- `banner`: Whether it goes from edge to edge at the top of a page, without a line and without corners.
- `action`: What stands at its end: a small button.
- `onClose`: Called by a cross at its end; no cross when null.

API: [AntAlert](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAlert-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
