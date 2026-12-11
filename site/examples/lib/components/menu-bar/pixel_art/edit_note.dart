import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelMenuBar(
          menus: [
            PixelMenuBarMenu(
              label: 'Edit',
              items: [
                PixelMenuBarItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                PixelMenuBarItem(
                  label: 'Clear review',
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const PixelGapY(6),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
