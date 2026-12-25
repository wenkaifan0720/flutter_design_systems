# Action sheet in Civic

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/civic.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/civic.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/civic.md) for a question that has to be answered.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a file action

```dart
import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicButton.secondary(
        expand: false,
        onPressed: () async {
          final pin = await showCivicActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: [
              CivicActionSheetAction(
                value: !pinned,
                label: pinned ? 'Unpin' : 'Pin',
              ),
            ],
          );
          if (mounted && pin != null) setState(() => pinned = pin);
        },
        child: const Text('File actions'),
      ),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: Where the sheet is raised from.
- `actions`: The choices, each with the value it returns and its text.
- `title`: Names the sheet over its choices.
- `message`: Says more under the title.
- `cancelLabel`: The label on the cancel button; null says Cancel in the reader’s language.

API: [showCivicActionSheet](https://pub.dev/documentation/civic_ui/latest/civic_ui/showCivicActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
