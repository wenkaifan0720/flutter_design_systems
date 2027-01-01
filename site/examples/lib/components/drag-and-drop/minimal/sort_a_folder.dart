import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class SortAFolder extends StatefulWidget {
  const SortAFolder({super.key});
  @override
  State<SortAFolder> createState() => _SortAFolderState();
}

class _SortAFolderState extends State<SortAFolder> {
  final folders = {
    'Bills': ['Invoice 30.pdf'],
    'House': ['Plan.png'],
    'Travel': <String>[],
  };
  final downloads = ['Invoice 31.pdf', 'Tickets.pdf', 'Garden.jpg'];

  bool isFolder(String? name) => folders.containsKey(name);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RawDragArea(
      child: SingleChildScrollView(
        child: Column(
          spacing: 16,
          children: [
            MinimalCard(
              padding: const EdgeInsets.all(4),
              child: MinimalTreeView<String>(
                semanticLabel: 'Folders',
                roots: [...folders.keys],
                childrenOf: (name) => folders[name] ?? const [],
                labelOf: (name) => name,
                initiallyExpanded: const ['Bills'],
                iconBuilder: (context, name, open) => Icon(
                  isFolder(name) ? LucideIcons.folder : LucideIcons.file,
                ),
                // From one folder to another.
                canMove: (move) =>
                    isFolder(move.parent) && !isFolder(move.node),
                onMove: (move) => setState(() {
                  folders[move.fromParent]!.removeAt(move.fromIndex);
                  folders[move.parent]!.insert(move.index, move.node);
                }),
                // From the list below.
                onWillAccept: (name, drag) => isFolder(name),
                onAccept: (folder, drag) => setState(() {
                  downloads.removeWhere(drag.items.contains);
                  folders[folder]!.addAll(drag.items.cast());
                }),
              ),
            ),
            if (downloads.isNotEmpty)
              MinimalCard(
                padding: EdgeInsets.zero,
                child: MinimalReorderableListView<String>(
                  items: downloads,
                  labelOf: (file) => file,
                  dragWithMouse: true,
                  onReorder: (from, to) => setState(
                    () => downloads.insert(to, downloads.removeAt(from)),
                  ),
                  itemBuilder: (context, file) => Text(file),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
