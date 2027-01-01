# Action sheet in Liquid Glass

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/liquid_glass.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md) for a question that has to be answered.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a file action

As on iOS, it opens from the button and has no Cancel: a tap outside, Escape or the system’s back closes it. With a Mac’s sizes it is an alert in the middle of the window, with a Cancel.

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
- `onOpenChanged`: Asks to open or close it; an answer, a tap beside it, Escape or the system's back close it.
- `title`: What it asks, in bold; none when null.
- `message`: More about it, in grey.
- `actions`: Its answers, from the top.
- `child`: What it comes out of: the button that asked.
- `GlassAlertAction`: An answer: its label, what it does, and whether it destroys something.

API: [GlassConfirmationDialog](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassConfirmationDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its label, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
