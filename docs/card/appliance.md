# Card in Appliance

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/appliance.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/appliance.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/appliance.md) for a single figure.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Pin a note

```dart
import 'package:appliance_ui/appliance_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: AppliancePanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            ApplianceButton(
              child: Text(pinned ? 'Unpin' : 'Pin'),
              onPressed: () => setState(() => pinned = !pinned),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: The content.
- `padding`: The space round `child`; null uses 16 on all sides.
- `onTap`: Called when the panel is pressed; null for a panel that can't be pressed.
- `semanticLabel`: The name for a screen reader, when the panel can be pressed.
- `clip`: Whether `child` is cut off at the round corners, as for a picture.
- `style`: Its style, over `ApplianceThemeData.panelStyle`.

API: [AppliancePanel](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/AppliancePanel-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
