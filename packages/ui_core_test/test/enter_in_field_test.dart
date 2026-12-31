// testEnterKeepsField on a combobox and a tag input.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/enter_in_field.dart';

Widget _entry(BuildContext context, RawComboboxField field) => RawTextField(
  controller: field.controller,
  focusNode: field.focusNode,
  onEditingComplete: field.submit,
);

void main() => testEnterKeepsField(
  app: (home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  ),
  fields: {
    'a combobox': () => RawCombobox<String>(
      options: const ['Hall', 'Garden'],
      fieldBuilder: _entry,
      optionBuilder: (context, option, _) => Text(option),
    ),
    'a tag input': () => RawTagInput<String>(
      values: const [],
      options: const ['Hall', 'Garden'],
      onChanged: (_) {},
      fieldBuilder: _entry,
      tagBuilder: (context, value, _) => Text(value),
      optionBuilder: (context, option, _) => Text(option),
    ),
  },
);
