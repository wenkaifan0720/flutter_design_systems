# Banner in Frosted Glass

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/frosted.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/frosted.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/frosted.md) for the state of one item.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Show a connection change

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          const FrostedBanner(
            title: Text('Sync paused'),
            icon: Icon(FrostedGlyphs.info),
            body: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        FrostedButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `icon`: Mark beside the notice.
- `title`: Names the condition.
- `body`: Explains what will happen to the edits.

API: [FrostedBanner](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** A banner doesn’t take the focus as it appears. Its buttons are Tab stops, in reading order.
- **Screen readers.** Most design systems read a banner out as it appears, its heading first. Say in the heading what happened: colour alone doesn’t.
- **Direction and type.** The words follow the reading direction and take as many lines as they need.
