// The slider parts: range slider, rating, meter.
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'sheet_kit.dart';

/// The sliders sheet.
class SlidersSheet extends StatelessWidget {
  /// The sheet.
  const SlidersSheet({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SheetSection(
        'Range slider',
        children: [
          Spec(
            'Live',
            width: 120,
            Live<PixelRangeValues>(
              initial: const PixelRangeValues(20, 70),
              builder: (context, values, set) => PixelRangeSlider(
                values: values,
                max: 100,
                divisions: 10,
                startLabel: 'Lowest price',
                endLabel: 'Highest price',
                onChanged: set,
              ),
            ),
          ),
          Spec(
            'Any value',
            width: 120,
            Live<PixelRangeValues>(
              initial: const PixelRangeValues(0.1, 0.45),
              builder: (context, values, set) =>
                  PixelRangeSlider(values: values, onChanged: set),
            ),
          ),
          const Spec(
            'Disabled',
            width: 120,
            PixelRangeSlider(
              values: PixelRangeValues(0.3, 0.6),
              onChanged: null,
            ),
          ),
        ],
      ),
      SheetSection(
        'Rating',
        children: [
          Spec(
            'Live',
            Live<double>(
              initial: 3,
              builder: (context, value, set) => PixelRating(
                value: value,
                onChanged: set,
                semanticLabel: 'Your rating',
              ),
            ),
          ),
          Spec(
            'Halves',
            Live<double>(
              initial: 2.5,
              builder: (context, value, set) => PixelRating(
                value: value,
                allowHalf: true,
                onChanged: set,
                semanticLabel: 'Your rating',
              ),
            ),
          ),
          const Spec(
            'Read-only, 3.7',
            PixelRating(
              value: 3.7,
              readOnly: true,
              onChanged: null,
              semanticLabel: 'Average rating',
            ),
          ),
          const Spec(
            'None yet',
            PixelRating(value: 0, onChanged: _ignore, semanticLabel: 'Rate'),
          ),
          const Spec(
            'Disabled',
            PixelRating(value: 4, onChanged: null, semanticLabel: 'Rating'),
          ),
        ],
      ),
      const SheetSection(
        'Meter',
        children: [
          Spec(
            'A reading',
            width: 80,
            PixelMeter(value: 0.6, semanticLabel: 'Volume'),
          ),
          Spec(
            'Good',
            width: 80,
            PixelMeter(
              value: 0.3,
              high: 0.8,
              low: 0.5,
              optimum: 0.2,
              semanticLabel: 'Disk used',
            ),
          ),
          Spec(
            'Warning',
            width: 80,
            PixelMeter(
              value: 0.65,
              high: 0.8,
              low: 0.5,
              optimum: 0.2,
              semanticLabel: 'Disk used',
            ),
          ),
          Spec(
            'Danger',
            width: 80,
            PixelMeter(
              value: 0.92,
              high: 0.8,
              low: 0.5,
              optimum: 0.2,
              semanticLabel: 'Disk used',
            ),
          ),
          Spec(
            'Empty',
            width: 80,
            PixelMeter(value: 0, semanticLabel: 'Score'),
          ),
        ],
      ),
    ],
  );
}

void _ignore(double _) {}
