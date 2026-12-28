# Banner in Adobe Spectrum

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/spectrum.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/spectrum.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/spectrum.md) for the state of one item.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Show a connection change

A screen reader says a negative alert by itself when it appears.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          const SpectrumInlineAlert(
            tone: SpectrumTone.notice,
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        SpectrumButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `message`: The text of the banner.
- `title`: A heading above the text.
- `tone`: What kind of message it is: neutral, informative, positive, notice or negative. It sets the icon and the colour.
- `icon`: An icon to show instead of the tone's own.
- `actions`: Buttons under the text.
- `onDismiss`: Called when the close button is pressed. Null hides the button.
- `fillStyle`: With a line round it, pale, or filled.

API: [SpectrumInlineAlert](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumInlineAlert-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
