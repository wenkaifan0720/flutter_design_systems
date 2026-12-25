# Disclosure in Cupertino (Flutter)

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/cupertino.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cupertino.md) for a note that leaves the page as it is.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Read pickup instructions

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 440,
    child: SingleChildScrollView(
      child: CupertinoExpansionTile(
        title: Text('Pickup instructions'),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Collect your parcel at the front desk.'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ReadPickup())),
  ),
);
```

## Parameters

- `title`: The row's heading; a tap on it opens and closes the section.
- `child`: The content shown while it is open.
- `controller`: Opens and closes it from code.
- `transitionMode`: Whether the content fades or scrolls into view.

API: [CupertinoExpansionTile](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoExpansionTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
