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

- `child`: What it holds.
- `padding`: Sets the space between the frame and its content.
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `semanticLabel`: What a screen reader calls a pressable plate.
- `clip`: Whether child is clipped to the plate's corners.
- `style`: Its style, over ApplianceThemeData.panelStyle.

API: [AppliancePanel](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/AppliancePanel-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the action inside the card and activate it with Enter or Space.
- **Screen readers.** Read the note, then the action. After pinning, its name changes to Unpin.
- **Direction and type.** The note and its action stay together when the leading edge changes in RTL. Try a narrow page at 200% text to see the note wrap.
