# Action sheet in Polariscope

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/polariscope.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/polariscope.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/polariscope.md) for a question that has to be answered.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a file action

The chosen action runs after the sheet has closed.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PolariscopeButton(
        onPressed: () => showPolariscopeActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            PolariscopeSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            PolariscopeSheetAction(
              'Unpin',
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `actions`: The choices: each a `PolariscopeSheetAction` with a label, `onPressed`, an optional icon and `isDestructiveAction`.
- `title`: A heading over the choices.
- `message`: A line under the heading.
- `cancelLabel`: The words on the separate Cancel plate.

API: [showPolariscopeActionSheet](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/showPolariscopeActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
