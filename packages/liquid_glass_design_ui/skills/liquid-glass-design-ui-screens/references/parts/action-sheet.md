# Action sheet: `GlassConfirmationDialog`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`GlassMenu`](menu.md) on a desktop.
- [`GlassSheet`](bottom-sheet.md) for details or a short task.
- [`showGlassAlert`](dialog.md) for a question that has to be answered.

## How it is made

`GlassConfirmationDialog(…)`

- `required bool open`: Whether it is there.
- `ValueChanged<bool>? onOpenChanged`: Asks to open or close it; an answer, a tap beside it, Escape or the system's back close it.
- `String? title`: What it asks, in bold; none when null.
- `String? message`: More about it, in grey.
- `required List<GlassAlertAction> actions`: Its answers, from the top.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `required Widget child`: What it comes out of: the button that asked.

Used with it: [`GlassAlertAction`](over-the-page.md), [`GlassButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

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
```
