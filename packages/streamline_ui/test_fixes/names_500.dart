// Names streamline_ui 5.0.0 gives the family's form. names_500.dart calls them as before `dart fix --apply`,
// names_500.dart.expect as after.
// ignore_for_file: unused_element
import 'package:streamline_ui/streamline_ui.dart';

Widget _period(String span, ValueChanged<String> onChanged) =>
    StreamlineSegmented<String>(
      options: const [
        StreamlineToggleOption(value: 'day', label: 'Day'),
        StreamlineToggleOption(value: 'week', label: 'Week'),
      ],
      value: span,
      onChanged: onChanged,
    );
