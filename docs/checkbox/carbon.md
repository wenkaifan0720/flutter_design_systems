# Checkbox in IBM Carbon

A checkbox answers one question with yes or no.

**Use it** in a form, for a choice that counts once the form is sent, such as asking for a receipt.

**Use instead:**

- [Switch](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/carbon.md) for a setting that changes at once.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md) for several choices under one question.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Request a receipt

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonCheckbox(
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
  const CarbonApp(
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
- `style`: Overrides, over `CarbonThemeData.checkboxStyle` (then `CarbonThemeData.toggleStyle`), for its state (selected while ticked or mixed): the box's fill (`RawStyle.backgroundColor`), line (`RawStyle.side`, else `RawStyle.sideColor`), outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`, each corner's step), `RawStyle.shadows` and size (`RawStyle.fixedSize`, at most `RawStyle.maximumSize`); the overlay round it (`RawStyle.overlayColor`); the tick's colour and side (`RawStyle.iconColor`, `RawStyle.iconSize`) and the spring it is drawn on with (`RawStyle.motion`); the text (`RawStyle.foregroundColor`, `RawStyle.textStyle`); the row's padding (`RawStyle.padding`) and minimum height (`RawStyle.minimumSize`, 44 of its own); its target (`RawStyle.tapTargetSize`), its pointer (`RawStyle.mouseCursor`) and the layers under and over the box (`RawStyle.backgroundBuilder`, `RawStyle.foregroundBuilder`).

API: [CarbonCheckbox](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the checkbox and press Space to change its state. Press Space again to clear it.
- **Screen readers.** Read the label and checked state at the control. The sentence below describes the result of that choice.
- **Direction and type.** The label and result use the page’s reading direction. Try larger text to inspect how they fit beside or below the checkbox.
