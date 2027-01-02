# Side sheet in Liquid Glass

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/liquid_glass.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/liquid_glass.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md) for a question that has to be answered.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Inspect a file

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

void main() => runApp(
  const GlassApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `open`: Whether it shows.
- `onOpenChanged`: Called when it is sent away: Escape, a tap beside it where it lies over the page, or a sheet pulled down.
- `inspector`: What it shows.
- `child`: The page beside it.
- `semanticLabel`: The name for a screen reader.

API: [GlassInspector](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassInspector-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
