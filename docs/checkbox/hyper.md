# Checkbox in HyperOS

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/hyper.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hyper.md) for several choices under one question.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Request a receipt

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperCheckbox(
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
  const HyperApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Whether the box is checked. Null shows a dash, with `tristate`.
- `onChanged`: Called with the new value. Null disables the box.
- `label`: The text beside the box. Pressing it checks the box as well.
- `semanticLabel`: The name of the box for a screen reader, when there is no label.
- `tristate`: Whether the box can also be mixed.
- `isError`: Whether to show an error: a red outline round the empty box, a red box with a tick.
- `style`: The levers for this checkbox: `accent` colours it when it is on, `corners: 0` makes it square, and `give: HyperGive.none` keeps it still under a finger.

API: [HyperCheckbox](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
