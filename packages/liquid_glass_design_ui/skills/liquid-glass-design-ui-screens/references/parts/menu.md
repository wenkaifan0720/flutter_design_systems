# Menu: `GlassMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`GlassMenuPicker`](select.md) for an answer in a form.
- [`GlassConfirmationDialog`](action-sheet.md) for the commands on one item on a phone.
- [`GlassPopover`](popover.md) for a note or a control of another kind.

## How it is made

`GlassMenu(…)`

- `required List<GlassMenuItem> items`: The rows.
- `VoidCallback? onPressed`: What a tap does, for a button that does one thing mostly and has a menu for the rest: a new note, and held, a new list or a new folder.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass for the button.
- `GlassShape shape = const GlassShape.capsule()`: The outline of the button.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls the button and the menu.
- `bool fixedOrder = false`: Whether the rows are always in the order of `items` from the top down, also where the menu opens upwards: for rows with an order of their own, as sizes or months.
- `required Widget child`: What is on the button.

## Its pieces

`GlassDevice`: `mobile`, `desktop`

`GlassKind`: `regular`, `clear`

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

Used with it: [`GlassDeviceScope`](app-and-page.md), [`GlassMenuItem`](over-the-page.md).

## Choose a sort order

Open Sort files and choose Date. The order is shown below the button. Open the menu again: Date is marked. Choose Name to go back.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});

  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            GlassMenuItem(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```

## Choose what to show

Open Photo options and choose Dates: the menu stays open for the next choice. Copy and Share, side by side at the top, close it.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseView extends StatefulWidget {
  const ChooseView({super.key});

  @override
  State<ChooseView> createState() => _ChooseViewState();
}

class _ChooseViewState extends State<ChooseView> {
  final shown = {'Names'};
  String done = 'none';

  void act(String what) => setState(() => done = what);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassMenu(
        semanticLabel: 'Photo options',
        items: [
          GlassMenuItem.icons([
            GlassMenuItem(
              label: 'Copy',
              icon: const Icon(CupertinoIcons.doc_on_doc),
              onPressed: () => act('Copied'),
            ),
            GlassMenuItem(
              label: 'Share',
              icon: const Icon(CupertinoIcons.share),
              onPressed: () => act('Shared'),
            ),
          ]),
          const GlassMenuItem.heading('Show'),
          for (final what in ['Names', 'Dates'])
            GlassMenuItem(
              label: what,
              checked: shown.contains(what),
              closeOnActivate: false,
              onPressed: () => setState(
                () =>
                    shown.contains(what) ? shown.remove(what) : shown.add(what),
              ),
            ),
        ],
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text('Photo options'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Shown: ${shown.isEmpty ? 'nothing' : shown.join(', ')}'),
      Text('Last action: $done', textAlign: TextAlign.center),
    ],
  );
}
```

## Tap for one action, hold for more

Press New note: a note is added. Hold it, or click it with the second mouse button: a menu opens with New List and New Folder.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class NewNote extends StatefulWidget {
  const NewNote({super.key});

  @override
  State<NewNote> createState() => _NewNoteState();
}

class _NewNoteState extends State<NewNote> {
  String added = 'nothing yet';

  void add(String what) => setState(() => added = what);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassMenu(
        semanticLabel: 'New note',
        onPressed: () => add('a note'),
        items: [
          GlassMenuItem(label: 'New List', onPressed: () => add('a list')),
          GlassMenuItem(label: 'New Folder', onPressed: () => add('a folder')),
        ],
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text('New note'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Added: $added'),
    ],
  );
}
```

## Choose all at once

Open Photos to print. Lake is marked, so All Photos has a line: some are chosen, not all. Choose All Photos, and every row is marked. Choose Moor, and the line is back.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class PrintPhotos extends StatefulWidget {
  const PrintPhotos({super.key});

  @override
  State<PrintPhotos> createState() => _PrintPhotosState();
}

class _PrintPhotosState extends State<PrintPhotos> {
  static const photos = ['Lake', 'Moor', 'Peak'];
  final printed = {'Lake'};

  void toggle(Iterable<String> which, {required bool on}) => setState(
    () => on ? printed.addAll(which) : printed.removeAll(which.toList()),
  );

  @override
  Widget build(BuildContext context) {
    final all = printed.length == photos.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassMenu(
          semanticLabel: 'Photos to print',
          items: [
            GlassMenuItem(
              label: 'All Photos',
              checked: all,
              mixed: printed.isNotEmpty && !all,
              closeOnActivate: false,
              onPressed: () => toggle(photos, on: !all),
            ),
            const GlassMenuItem.divider(),
            for (final photo in photos)
              GlassMenuItem(
                label: photo,
                checked: printed.contains(photo),
                closeOnActivate: false,
                onPressed: () => toggle([photo], on: !printed.contains(photo)),
              ),
          ],
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text('Photos to print'),
          ),
        ),
        const SizedBox(height: 12),
        Text('${printed.length} of ${photos.length} photos'),
      ],
    );
  }
}
```

## Hold Option for another action

Open File options and hold Option, on other systems than a Mac Alt: Open becomes Open in New Window, and Copy becomes Copy Path. Let go, and they are back.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CopyPath extends StatefulWidget {
  const CopyPath({super.key});

  @override
  State<CopyPath> createState() => _CopyPathState();
}

class _CopyPathState extends State<CopyPath> {
  String done = 'none';

  void act(String what) => setState(() => done = what);

  // Only with a Mac's sizes does a menu follow the Option key.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.desktop,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassMenu(
          semanticLabel: 'File options',
          items: [
            GlassMenuItem(
              label: 'Open',
              onPressed: () => act('Opened'),
              alternate: GlassMenuItem(
                label: 'Open in New Window',
                onPressed: () => act('Opened in a new window'),
              ),
            ),
            GlassMenuItem(
              label: 'Copy',
              onPressed: () => act('Copied'),
              alternate: GlassMenuItem(
                label: 'Copy Path',
                onPressed: () => act('Copied the path'),
              ),
            ),
          ],
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text('File options'),
          ),
        ),
        const SizedBox(height: 12),
        Text('Last action: $done'),
      ],
    ),
  );
}
```
