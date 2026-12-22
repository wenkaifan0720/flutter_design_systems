import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});

  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 110,
      child: GlassList(
        children: [
          if (archived)
            Center(
              child: GlassButton(
                onPressed: () => setState(() {
                  archived = false;
                  read = false;
                }),
                child: const Text('Restore note'),
              ),
            )
          else
            GlassListSection(
              children: [
                GlassSwipeRow(
                  endActions: [
                    GlassSwipeAction(
                      label: 'Archive',
                      icon: const Icon(CupertinoIcons.archivebox_fill),
                      color: const Color(0xFF5856D6),
                      onPressed: () => setState(() => archived = true),
                    ),
                  ],
                  child: GlassListRow(
                    title: const Text('Route note'),
                    subtitle: Text(read ? 'Read' : 'Unread'),
                    onTap: () => setState(() => read = !read),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}
