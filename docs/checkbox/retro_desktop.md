# Checkbox in Retro Desktop

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/retro_desktop.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/retro_desktop.md) for several choices under one question.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Request a receipt

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class RequestReceipt extends StatefulWidget {
  const RequestReceipt({super.key});

  @override
  State<RequestReceipt> createState() => _RequestReceiptState();
}

class _RequestReceiptState extends State<RequestReceipt> {
  bool receipt = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopCheckbox(
            semanticLabel: 'Email receipt',
            value: receipt,
            onChanged: (next) => setState(() => receipt = next ?? false),
          ),
          const SizedBox(height: 12),
          Text(
            receipt ? 'Email receipt requested' : 'No email receipt requested',
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the choice.
- `value`: Whether a receipt is requested.
- `onChanged`: Updates the request when the checkbox changes.

API: [RetroDesktopCheckbox](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
