import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class PutFilesAway extends StatefulWidget {
  const PutFilesAway({super.key});
  @override
  State<PutFilesAway> createState() => _PutFilesAwayState();
}

class _PutFilesAwayState extends State<PutFilesAway> {
  final folders = {'Bills': 2, 'House': 5, 'Travel': 0};
  List<String> files = ['Invoice 31.pdf', 'Invoice 32.pdf', 'Tickets.pdf'];
  Set<String> selected = {};

  void put(List<String> moved, String folder) {
    final before = files;
    setState(() {
      files = [...files]..removeWhere(moved.contains);
      selected = selected.difference({...moved});
      folders[folder] = folders[folder]! + moved.length;
    });
    showMinimalSnackBar(
      context,
      'Put in $folder',
      actionLabel: 'Undo',
      onAction: () => setState(() {
        files = before;
        folders[folder] = folders[folder]! - moved.length;
      }),
    );
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RawDragArea(
      // Drag one of them, and all go along.
      selected: selected,
      child: SingleChildScrollView(
        child: Column(
          spacing: 16,
          children: [
            MinimalCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final MapEntry(key: folder, value: count)
                      in folders.entries)
                    MinimalDragTarget<String>(
                      label: folder,
                      onAccept: (drag) => put(drag.items, folder),
                      child: MinimalListTile(
                        icon: const Icon(LucideIcons.folder),
                        title: Text(folder),
                        meta: Text('$count'),
                      ),
                    ),
                ],
              ),
            ),
            if (files.isNotEmpty)
              MinimalCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final file in files)
                      MinimalDraggable<String>(
                        data: file,
                        label: file,
                        icon: const Icon(LucideIcons.file),
                        onPressed: () => setState(() {
                          selected = selected.contains(file)
                              ? selected.difference({file})
                              : {...selected, file};
                        }),
                        child: MinimalListTile(
                          icon: const Icon(LucideIcons.file),
                          title: Text(file),
                          selected: selected.contains(file),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
