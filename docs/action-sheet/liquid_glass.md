# Action sheet in Liquid Glass

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/liquid_glass.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md) for a question that has to be answered.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a file action

As on iOS, it comes out of the button and shows no Cancel: a tap beside it, Escape or the system's back put it away.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});

  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool open = false;
  bool pinned = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassConfirmationDialog(
        open: open,
        onOpenChanged: (next) => setState(() => open = next),
        title: 'File actions',
        actions: [
          GlassAlertAction(
            label: 'Pin',
            onPressed: () => setState(() => pinned = true),
          ),
          GlassAlertAction(
            label: 'Unpin',
            onPressed: () => setState(() => pinned = false),
          ),
        ],
        child: GlassButton(
          onPressed: () => setState(() => open = true),
          expanded: open,
          child: const Text('File actions'),
        ),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `open`: Whether it is there.
- `onOpenChanged`: Asks to open or close it: an answer, a tap beside it, Escape or the system's back close it.
- `title`: What it asks, in bold.
- `message`: More about it, in grey.
- `actions`: Its answers, from the top.
- `child`: What it comes out of: the button that asked.
- `GlassAlertAction`: An answer: its words, what it does, and whether it destroys something. One that cancels is not shown; it runs when the dialog is put away without an answer.

API: [GlassConfirmationDialog](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassConfirmationDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
