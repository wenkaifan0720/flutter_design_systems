import 'package:studio_ui/studio_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});
  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StudioMenuBar(
          menus: [
            StudioMenuBarMenu(Text('Edit'), [
              StudioMenuItem(
                label: Text('Mark reviewed'),
                onPressed: () => setState(() => reviewed = true),
              ),
              StudioMenuItem(
                label: Text('Clear review'),
                onPressed: () => setState(() => reviewed = false),
              ),
            ]),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
