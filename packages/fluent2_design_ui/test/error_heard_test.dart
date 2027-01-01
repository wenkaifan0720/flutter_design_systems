// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => Fluent2App(home: home),
  fields: {
    'a checkbox group': (error) => Fluent2CheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
  },
);
