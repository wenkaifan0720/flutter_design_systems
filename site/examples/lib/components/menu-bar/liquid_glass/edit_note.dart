import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});

  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  // On macOS the menus go to the system's own bar at the top of the screen; elsewhere a bar of titles is drawn over the page.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: GlassMenuBar(
      menus: [
        GlassMenuItem.submenu(
          label: 'Edit',
          items: [
            GlassMenuItem(
              label: 'Mark reviewed',
              onSelected: () => setState(() => reviewed = true),
            ),
            GlassMenuItem(
              label: 'Clear review',
              onSelected: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ],
      child: Center(child: Text(reviewed ? 'Reviewed' : 'Draft')),
    ),
  );
}
