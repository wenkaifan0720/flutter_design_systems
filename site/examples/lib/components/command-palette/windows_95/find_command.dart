import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Button(
        onPressed: () => showWin95CommandPalette(
          context,
          commands: [
            Win95Command(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            Win95Command(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
