// Names polariscope_ui 5.0.0 gives the family's form. names_500.dart calls them as before `dart fix --apply`,
// names_500.dart.expect as after.
// ignore_for_file: unused_element
import 'package:polariscope_ui/polariscope_ui.dart';

Widget _period(String span, ValueChanged<String> onChanged) =>
    PolariscopeSegmented<String>(
      options: const [
        PolariscopeToggleOption(value: 'day', label: 'Day'),
        PolariscopeToggleOption(value: 'week', label: 'Week'),
      ],
      value: span,
      onChanged: onChanged,
    );

Widget _volume(Widget slider) => FieldFrame(
  label: 'Volume',
  window: slider,
  helperText: null,
  errorText: null,
  enabled: true,
);
