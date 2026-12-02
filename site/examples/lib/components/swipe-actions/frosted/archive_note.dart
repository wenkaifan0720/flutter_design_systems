import 'package:frosted_ui/frosted_ui.dart';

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
    child: archived
        ? FrostedButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: Text('Restore note'),
          )
        : FrostedSwipeActions(
            trailing: [
              FrostedSwipeAction(
                label: Text('Archive'),
                icon: Icon(FrostedGlyphs.file),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: FrostedListTile(
              title: Text('Route note'),
              meta: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}
