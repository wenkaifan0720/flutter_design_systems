import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});

  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                HologramButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : HologramStatusView(
              icon: const Icon(LucideIcons.bookOpen),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                HologramButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
