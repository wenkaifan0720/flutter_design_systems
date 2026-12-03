// The docs site's range slider example for Civic, turned off (no onChanged).
// ignore_for_file: unused_element, unused_field, prefer_final_fields
import 'package:civic_ui/civic_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  RawRangeValues prices = const RawRangeValues(40, 120);

  @override
  Widget build(BuildContext context) => CivicRangeSlider(
    labelText: 'Price',
    values: prices,
    max: 200,
    divisions: 20,
    valueLabel: (price) => '\$${price.round()}',
    onChanged: null,
  );
}
