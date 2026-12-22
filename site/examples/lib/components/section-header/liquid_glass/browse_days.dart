import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowseDays extends StatefulWidget {
  const BrowseDays({super.key});

  @override
  State<BrowseDays> createState() => _BrowseDaysState();
}

class _BrowseDaysState extends State<BrowseDays> {
  bool tomorrow = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassListSection(
                header: Text(tomorrow ? 'Tomorrow' : 'Today'),
                children: [
                  GlassListRow(
                    title: Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: GlassButton(
                  onPressed: () => setState(() => tomorrow = !tomorrow),
                  child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
