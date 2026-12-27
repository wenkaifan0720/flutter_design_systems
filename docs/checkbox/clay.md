# Checkbox in Claymorphism

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/clay.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/clay.md) for several choices under one question.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Request a receipt

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayCheckbox(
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
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `semanticLabel`: What a screen reader calls it, when no label beside it says.
- `value`: Whether it is checked; null is mixed, with tristate.
- `onChanged`: Called with the next value; null turns it off.

API: [ClayCheckbox](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
