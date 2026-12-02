import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerMenuBar(
          menus: [
            LacquerMenuBarMenu(
              label: Text('Edit'),
              items: [
                LacquerMenuItem(
                  label: Text('Mark reviewed'),
                  onPressed: () => setState(() => reviewed = true),
                ),
                LacquerMenuItem(
                  label: Text('Clear review'),
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
