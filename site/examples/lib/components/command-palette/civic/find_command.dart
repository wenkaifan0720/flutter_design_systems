import 'package:civic_ui/civic_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});
  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  String status = 'Draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicButton.secondary(
        expand: false,
        onPressed: () => showCivicCommandPalette(
          context: context,
          commands: [
            RawCommand(
              label: 'Review note',
              group: 'Note',
              onPressed: () => setState(() => status = 'Reviewed'),
            ),
            RawCommand(
              label: 'Reset note',
              group: 'Note',
              onPressed: () => setState(() => status = 'Draft'),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      Text('Note: $status'),
    ],
  );
}
