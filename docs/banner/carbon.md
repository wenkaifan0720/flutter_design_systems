# Banner in IBM Carbon

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/carbon.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/carbon.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/carbon.md) for the state of one item.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Show a connection change

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          const CarbonBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        CarbonButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `title`: What it says first, in `heading-compact-01` (a `Text` takes it).
- `message`: Carbon's subtitle, beside the title in `body-compact-01`.
- `tone`: Its kind: info, success, warning or danger (Carbon's error); neutral is Carbon's `info-square`.
- `icon`: Its icon; null: Carbon's status icon for `tone`.
- `actions`: Keys at its end (Carbon's actionable notification).
- `lowContrast`: Carbon's `lowContrast`.
- `onClose`: Called by the close key; null: no close key (`hideCloseButton`).
- `live`: Whether a screen reader says it as it arrives.
- `style`: Overrides, over `CarbonThemeData.bannerStyle`: its background (`RawStyle.backgroundColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its icon (`RawStyle.iconColor`, `RawStyle.iconSize`) and its size.

API: [CarbonBanner](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
