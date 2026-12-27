# Action sheet in IBM Carbon

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/carbon.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/carbon.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/carbon.md) for a question that has to be answered.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a file action

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonButton(
        onPressed: () async {
          final choice = await showCarbonActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              CarbonSheetAction(label: 'Pin', value: true),
              CarbonSheetAction(label: 'Unpin', value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: The context the sheet opens over.
- `actions`: The choices, in reading order: each a `CarbonSheetAction` with its label, value and icon, a destructive one in the error colour.
- `title`: Names the item or set of actions.
- `message`: Optional explanation above the choices.
- `cancelLabel`: The label on the cancel key under the rule; the locale’s Cancel by default.
- `style`: Overrides, over `CarbonThemeData.actionSheetStyle`, for the sheet and the title’s text.

API: [showCarbonActionSheet](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/showCarbonActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
