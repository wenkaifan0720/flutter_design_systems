import 'package:windows_95_ui/windows_95_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Win95Card(
        title: const Text('Route note'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            Win95Button(
              onPressed: () => setState(() => pinned = !pinned),
              child: Text(pinned ? 'Unpin' : 'Pin'),
            ),
          ],
        ),
      ),
    ),
  );
}
