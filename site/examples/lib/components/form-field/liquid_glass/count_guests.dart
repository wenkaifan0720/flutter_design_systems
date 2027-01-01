import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CountGuests extends StatefulWidget {
  const CountGuests({super.key});

  @override
  State<CountGuests> createState() => _CountGuestsState();
}

class _CountGuestsState extends State<CountGuests> {
  double guests = 4;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SizedBox(
      height: 210,
      child: GlassList(
        children: [
          GlassListSection(
            header: const Text('Dinner'),
            children: [
              const GlassListRow(
                title: Text('Table'),
                additionalInfo: Text('By the window'),
              ),
              GlassListRow(
                title: const Text('Guests'),
                trailing: GlassNumberField(
                  semanticLabel: 'Guests',
                  min: 1,
                  value: guests,
                  errorText: guests > 4 ? 'This table seats four.' : null,
                  onChanged: (next) => setState(() => guests = next ?? guests),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
