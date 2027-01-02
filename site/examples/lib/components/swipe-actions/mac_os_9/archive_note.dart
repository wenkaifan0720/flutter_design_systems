import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        ? MacOs9Button(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : MacOs9SwipeActions(
            endActions: [
              MacOs9SwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: MacOs9ListTile(
              title: const Text('Route note'),
              description: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}
