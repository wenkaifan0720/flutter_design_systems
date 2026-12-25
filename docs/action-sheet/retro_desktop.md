# Action sheet in Retro Desktop

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/retro_desktop.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/retro_desktop.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/retro_desktop.md) for a question that has to be answered.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a file action

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopButton(
          Text('File actions'),
          onPressed: () => showRetroDesktopActionSheet(
            context,
            title: 'File actions',
            actions: [
              RetroDesktopActionSheetAction(
                'Pin',
                onPressed: () => setState(() => pinned = true),
              ),
              RetroDesktopActionSheetAction(
                'Unpin',
                onPressed: () => setState(() => pinned = false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(pinned ? 'Pinned' : 'Unpinned'),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `title`: Heading above the choices.
- `actions`: Buttons shown in the sheet.
- `cancelLabel`: The label on the separate cancel button.

API: [showRetroDesktopActionSheet](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/showRetroDesktopActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
