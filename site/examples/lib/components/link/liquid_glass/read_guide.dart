import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => GlassLink(
    onPressed: () => Navigator.of(context).push<void>(
      GlassPageRoute<void>(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Borrow a book for up to three weeks.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                GlassLink(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to library'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    child: const Text('Reading guide'),
  );
}
