import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
                GlassButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : GlassEmptyState(
              icon: const Icon(CupertinoIcons.book),
              title: const Text('No books yet'),
              description: const Text('Books you save will appear here.'),
              actions: [
                GlassEmptyStateAction(
                  label: 'Add book',
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}
