# Checkbox in Cupertino (Flutter)

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/cupertino.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cupertino.md) for several choices under one question.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Request a receipt

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
        CupertinoListTile(
          leading: CupertinoCheckbox(
            value: receipt,
            onChanged: (next) => setState(() => receipt = next ?? false),
          ),
          title: const Text('Email receipt'),
          onTap: () => setState(() => receipt = !receipt),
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
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: RequestReceipt())),
  ),
);
```

## Parameters

- `value`: Whether the box is checked; null is the mixed state when tristate.
- `onChanged`: Called with the next value; null disables the box.
- `tristate`: Whether the box cycles through a mixed state.
- `activeColor`: The fill of a checked box.
- `semanticLabel`: The box's name for a screen reader when no row names it.

API: [CupertinoCheckbox](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
