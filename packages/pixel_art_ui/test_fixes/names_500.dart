// Names pixel_art_ui 5.0.0 gives the family's form. names_500.dart calls them as before `dart fix --apply`,
// names_500.dart.expect as after.
// ignore_for_file: unused_element
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _period(String span, ValueChanged<String> onChanged) =>
    PixelSegmented<String>(
      options: const [
        PixelToggleOption(value: 'day', label: 'Day'),
        PixelToggleOption(value: 'week', label: 'Week'),
      ],
      value: span,
      onChanged: onChanged,
    );
