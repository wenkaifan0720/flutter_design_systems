# Divider in Retro Desktop

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/retro_desktop.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/retro_desktop.md) for a part that stands by itself.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read a receipt

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SplitReceipt extends StatefulWidget {
  const SplitReceipt({super.key});
  @override
  State<SplitReceipt> createState() => _SplitReceiptState();
}

class _SplitReceiptState extends State<SplitReceipt> {
  bool delivery = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Subtotal £12'),
          const SizedBox(height: 12),
          const RetroDesktopDivider(),
          const SizedBox(height: 12),
          Text(delivery ? 'Total £15' : 'Total £12'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(delivery ? 'Remove delivery' : 'Add delivery'),
            onPressed: () => setState(() => delivery = !delivery),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `indent`: Space before the divider in reading order.
- `endIndent`: Space after the divider in reading order.
- `style`: Overrides the component’s themed appearance for this instance.

API: [RetroDesktopDivider](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
