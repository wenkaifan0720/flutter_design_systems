# Menu in Liquid Glass

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/liquid_glass.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/liquid_glass.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md) for a note or a control of another kind.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a sort order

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

void main() => runApp(
  const GlassApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Choose what to show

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

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseView()),
  ),
);
```

## Tap for one action, hold for more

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

void main() => runApp(
  const GlassApp(
    home: Center(child: NewNote()),
  ),
);
```

## Choose all at once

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

void main() => runApp(
  const GlassApp(
    home: Center(child: PrintPhotos()),
  ),
);
```

## Hold Option for another action

Only a menu with a Mac’s sizes does it, and no finger can hold Option. Put these commands in another place too.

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

void main() => runApp(
  const GlassApp(
    home: Center(child: CopyPath()),
  ),
);
```

## Parameters

- `items`: The rows.
- `onPressed`: What a tap does, for a button that does one thing mostly and has a menu for the rest: a new note, and held, a new list or a new folder.
- `fixedOrder`: Whether the rows are always in the order of `items` from the top down, also where the menu opens upwards: for rows with an order of their own, as sizes or months.
- `child`: What is on the button.
- `semanticLabel`: What a screen reader calls the button and the menu.
- `kind`: Regular or clear glass for the button.
- `shape`: The outline of the button.
- `GlassMenuItem`: One line of a menu: something to do, a submenu of more of them, a few of them side by side as icons, or a heading or a line between groups of rows.

API: [GlassMenu](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMenu-class.html)

## Parameters of GlassMenuItem

- `GlassMenuItem.icons`: Makes a row of a few actions side by side, shown by their icons.
- `GlassMenuItem.heading`: Makes a small grey heading over the rows after it.
- `checked`: Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked.
- `mixed`: Whether it stands for several that are not all the same, as Bold does for words of which some are: a short line in the place of the check, and a screen reader hears it mixed.
- `closeOnActivate`: Whether the menu closes as the row is chosen.
- `shortcut`: Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac).
- `alternate`: What the row is instead while Option is held, Alt on other systems, as Close Window is Close All Windows in a Mac's menus: its name, its icon, its shortcut and what it does change together, in the same place, and back as the key is let go.

API: [GlassMenuItem](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMenuItem-class.html)

## Parameters of GlassContextMenu

- `items`: The rows of the menu, in order.
- `child`: What is held.
- `preview`: What comes out of `child`, centred where `child` is; `child` itself, a little larger, when null.
- `previewShape`: The outline of what is lifted: it is clipped to it, and its shadow follows it.
- `onPreviewTap`: Called on a tap of what is lifted, once the menu has begun to close; a tap there only closes it when null.
- `semanticLabel`: The name for a screen reader.

API: [GlassContextMenu](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassContextMenu-class.html)

## Parameters of GlassDraggable

- `data`: What a `DragTarget` gets.
- `child`: What can be carried off.
- `enabled`: Whether it can be carried off now: not while a list is edited, for one.
- `feedback`: What goes with the finger; `child` in its own size, with a shadow round `shape`, when null.
- `childWhenDragging`: What stands in the place of `child` meanwhile; nothing, and the place stays as large as it is, when null.
- `axis`: The way it can go, as `Draggable.axis`; any when null.
- `onDragStarted`: Called as it comes off the page.
- `onDragEnd`: Called as it is let go.
- `onDraggableCanceled`: Called when it was let go where nothing takes it, or given up with Escape, as it sets off back to its place.
- `shape`: The outline of the shadow under `child` on its way.

API: [GlassDraggable](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassDraggable-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In most design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
