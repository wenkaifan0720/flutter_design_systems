# Tree view: `Fluent2Tree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`Fluent2Breadcrumb`](breadcrumbs.md) for the way back from one page.
- [`Fluent2Accordion`](accordion.md) for a single level.
- [`Fluent2NavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`Fluent2Tree<T>(…)`

- `required List<Fluent2TreeItem<T>> items`: The items at the top, in order.
- `T? value`: The value of the selected item, such as the document that is shown.
- `ValueChanged<T>? onChanged`: Called with the value of a pressed item without children.
- `bool selectsBranches = false`: Whether an item with children can be selected too: a press calls `onChanged` with it, and only its arrow opens it.
- `Set<T>? selected`: The values of the checked items.
- `ValueChanged<Set<T>>? onSelectionChanged`: Called with the values of all checked items when the user checks or unchecks one; null disables the boxes.
- `Set<T>? expanded`: The values of the open items, to open them from code: update it in `onExpansionChanged`.
- `Set<T>? initiallyExpanded`: The values of the items that are open at first, without `expanded`.
- `void Function(T, bool)? onExpansionChanged`: Called when an item is opened or closed.
- `Future<void> Function(T)? onLoad`: Gets the children of an item with `Fluent2TreeItem.loadsChildren` as it is opened: put them into `items`.
- `Fluent2TreeSize size = Fluent2TreeSize.medium`: The height of the rows, where they aren't those of a phone or of Windows (`Fluent2Device`).
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`Fluent2TreeItem<T>(value, label, …)`: An item of a `Fluent2Tree`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `Widget? openIcon`: The icon while the item is open; `icon` when null.
- `String? aside`: A small text at the end, such as a count.
- `List<Fluent2TreeItem<T>> children = const []`: The items inside it.
- `bool loadsChildren = false`: Whether it can be opened although it has no `children` yet: `Fluent2Tree.onLoad` gets them then.

`Fluent2TreeSize`: `small`, `medium`

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class BrowseFolders extends StatelessWidget {
  const BrowseFolders({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const Fluent2Tree<String>(
        semanticLabel: 'Folders',
        items: [
          Fluent2TreeItem(
            'files',
            'Files',
            children: [
              Fluent2TreeItem('notes', 'Notes'),
              Fluent2TreeItem('maps', 'Maps'),
            ],
          ),
        ],
      ),
    ),
  );
}
```

## Check several items

Check Photos, and both pictures in it are checked. Uncheck one of them, and the box of the folder shows that only some are.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ChooseFiles extends StatefulWidget {
  const ChooseFiles({super.key});
  @override
  State<ChooseFiles> createState() => _ChooseFilesState();
}

class _ChooseFilesState extends State<ChooseFiles> {
  Set<String> chosen = {'hut'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Fluent2Tree<String>(
        semanticLabel: 'Files to copy',
        initiallyExpanded: const {'photos'},
        selected: chosen,
        onSelectionChanged: (values) => setState(() => chosen = values),
        items: const [
          Fluent2TreeItem(
            'photos',
            'Photos',
            icon: Icon(Fluent2Icons.folder),
            children: [
              Fluent2TreeItem(
                'hut',
                'The hut.jpg',
                icon: Icon(Fluent2Icons.image),
              ),
              Fluent2TreeItem(
                'pass',
                'Over the pass.jpg',
                icon: Icon(Fluent2Icons.image),
              ),
            ],
          ),
          Fluent2TreeItem(
            'route',
            'Route.pdf',
            icon: Icon(Fluent2Icons.document),
          ),
        ],
      ),
    ),
  );
}
```

## Load a folder as it opens

For folders on a server. Open one: a spinner takes the place of its arrow until its files are there. Closed and opened again, it still has them.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class LoadFolders extends StatefulWidget {
  const LoadFolders({super.key});
  @override
  State<LoadFolders> createState() => _LoadFoldersState();
}

class _LoadFoldersState extends State<LoadFolders> {
  final files = <String, List<String>>{};
  String? shown;

  // Here your app asks its server.
  Future<void> load(String folder) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => files[folder] = ['$folder 1.pdf', '$folder 2.pdf']);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Fluent2Tree<String>(
        semanticLabel: 'Folders on the server',
        value: shown,
        onChanged: (file) => setState(() => shown = file),
        onLoad: load,
        items: [
          for (final folder in ['Invoices', 'Letters'])
            Fluent2TreeItem(
              folder,
              folder,
              icon: const Icon(Fluent2Icons.folder),
              loadsChildren: true,
              children: [
                for (final name in files[folder] ?? const <String>[])
                  Fluent2TreeItem(
                    name,
                    name,
                    icon: const Icon(Fluent2Icons.document),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}
```
