// The docs site's range slider example for Terminal, turned off (no onChanged).
// ignore_for_file: unused_element, unused_field, prefer_final_fields
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const RawRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          onChanged: null,
          semanticFormatterCallback: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('\$${prices.start.round()} – \$${prices.end.round()}'),
      ],
    ),
  );
}
