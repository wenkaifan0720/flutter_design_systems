# Checkbox in Sketch

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/sketch.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/sketch.md) for several choices under one question.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Request a receipt

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchCheckbox(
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
  const SketchApp(
    home: Center(child: RequestReceipt()),
  ),
);
```

## Parameters

- `value`: Ticked, not, or (with `tristate`) null for mixed.
- `onChanged`: Called with the next value; null turns it off.
- `tristate`: Whether null (mixed) is one of its values.
- `isError`: Whether its value is wrong.
- `label`: Its text, beside the box at its end; the row is the target and a screen reader reads them as its name.
- `semanticLabel`: What a screen reader calls it; `label`'s text when null.
- `focusNode`: Its focus node.
- `style`: Overrides, over `SketchThemeData.toggleStyle`: `RawStyle.backgroundColor` and `RawStyle.sideColor` the box's, `RawStyle.corners` its corners' steps.

API: [SketchCheckbox](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
