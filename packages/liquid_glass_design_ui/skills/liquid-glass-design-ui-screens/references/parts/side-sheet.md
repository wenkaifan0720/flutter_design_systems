# Side sheet: `GlassInspector`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`GlassSheet`](bottom-sheet.md) on a phone.
- [`showGlassAlert`](dialog.md) for a question that has to be answered.

## How it is made

`GlassInspector(…)`

- `required bool open`: Whether it shows.
- `ValueChanged<bool>? onOpenChanged`: Called when it is sent away: Escape, a tap beside it where it lies over the page, or a sheet pulled down.
- `required Widget inspector`: What it shows.
- `required Widget child`: The page beside it.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`GlassButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class InspectFile extends StatefulWidget {
  const InspectFile({super.key});

  @override
  State<InspectFile> createState() => _InspectFileState();
}

class _InspectFileState extends State<InspectFile> {
  bool open = false;

  // An inspector: beside the page on a wide window, a sheet from the bottom on a narrow one.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 260,
    child: GlassInspector(
      open: open,
      onOpenChanged: (next) => setState(() => open = next),
      semanticLabel: 'File details',
      inspector: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              'File details',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            Text('Owner: Mara Chen'),
            Text('Last edited: 14 June'),
          ],
        ),
      ),
      child: Center(
        child: GlassButton(
          onPressed: () => setState(() => open = !open),
          expanded: open,
          child: Text(open ? 'Hide details' : 'File details'),
        ),
      ),
    ),
  );
}
```
