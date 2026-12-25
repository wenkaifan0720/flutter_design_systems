# Checkbox in Streamline

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/streamline.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/streamline.md) for several choices under one question.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Request a receipt

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamlineCheckbox(
          label: const Text('Email receipt'),
          value: receipt,
          onChanged: (next) => setState(() => receipt = next ?? false),
        ),
        const SizedBox(height: 12),
        Text(
          receipt ? 'Email receipt requested' : 'No email receipt requested',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Whether it is checked; null is mixed, with `tristate`.
- `onChanged`: Receives the next value; null turns it off.
- `label`: Words beside the box, one target with it.
- `semanticLabel`: Names the box for a screen reader when it has no label.
- `tristate`: Whether it cycles through mixed.
- `isError`: Whether the choice is in error: an error mark stands after the label.

API: [StreamlineCheckbox](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
