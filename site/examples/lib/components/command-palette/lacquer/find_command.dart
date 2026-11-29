import 'package:flutter/widgets.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(onPressed: () => showLacquerCommandPalette(
          context,
          commands: [
            LacquerCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            LacquerCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ), child: const Text('Commands'),),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
