// Names hologram_ui 5.0.0 gives the family's form. names_500.dart calls them as before `dart fix --apply`,
// names_500.dart.expect as after.
// ignore_for_file: unused_element
import 'package:hologram_ui/hologram_ui.dart';

Widget _period(String span, ValueChanged<String> onChanged) =>
    HologramSegmented<String>(
      options: const [
        HologramToggleOption(value: 'day', label: 'Day'),
        HologramToggleOption(value: 'week', label: 'Week'),
      ],
      value: span,
      onChanged: onChanged,
    );

Future<void> _start() => loadHologramFonts();
