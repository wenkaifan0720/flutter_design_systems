import 'package:hologram_ui/hologram_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});

  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) {
    final type = HologramTheme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: HologramCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Route note', style: type.title),
              const SizedBox(height: 8),
              const Text('Meet at the west entrance.'),
              const SizedBox(height: 16),
              HologramButton(
                onPressed: () => setState(() => pinned = !pinned),
                child: Text(pinned ? 'Unpin' : 'Pin'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
