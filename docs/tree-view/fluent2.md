# Tree view in Fluent

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/fluent2.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/fluent2.md) for the main places of an app.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Browse folders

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: BrowseFolders()),
  ),
);
```

## Check several items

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: ChooseFiles()),
  ),
);
```

## Load a folder as it opens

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: LoadFolders()),
  ),
);
```

## Parameters

- `items`: The items at the top, in order.
- `value`: The value of the selected item, such as the document that is shown.
- `onChanged`: Called with the value of a pressed item without children.
- `selectsBranches`: Whether an item with children can be selected too: a press calls `onChanged` with it, and only its arrow opens it.
- `selected`: The values of the checked items.
- `onSelectionChanged`: Called with the values of all checked items when the user checks or unchecks one; null disables the boxes.
- `expanded`: The values of the open items, to open them from code: update it in `onExpansionChanged`.
- `initiallyExpanded`: The values of the items that are open at first, without `expanded`.
- `onExpansionChanged`: Called when an item is opened or closed.
- `onLoad`: Gets the children of an item with `Fluent2TreeItem.loadsChildren` as it is opened: put them into `items`.
- `size`: The height of the rows, where they aren't those of a phone or of Windows (`Fluent2Device`).
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `Fluent2ComponentThemes.tree`, around the whole component; see `Fluent2Styled`.

API: [Fluent2Tree](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Tree-class.html)

## Shared behaviour

- **Keyboard and focus.** The tree is one Tab stop. Up and Down go from row to row, Right opens a branch or goes into it, Left closes it or goes out to its parent, and Home and End go to the ends. Enter opens a row.
- **Screen readers.** Each row is read with its level and whether it is open.
- **Direction and type.** In right-to-left text Left opens a branch and Right closes it.
