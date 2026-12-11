import 'package:pixel_art_ui/pixel_art_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});

  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelButton(
        onPressed: () => showPixelCommandPalette(
          context,
          commands: [
            PixelCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            PixelCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const PixelGapY(6),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
