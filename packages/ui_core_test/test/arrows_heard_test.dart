// testArrowsHeard on a menu, a select and a combobox drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/arrows_heard.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

Widget _button(String label, VoidCallback? onPressed) => RawButton(
  onPressed: onPressed,
  minimumSize: const Size(80, 40),
  builder: (context, states, _) => Text(label),
);

void main() => testArrowsHeard(
  app: _app,
  lists: {
    'a menu': (
      () => RawPopover(
        arrowKeyNavigation: true,
        semanticLabel: 'More',
        anchorBuilder: (context, anchor) => _button('More', anchor.toggle),
        overlayBuilder: (context, info) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final label in ['Rename', 'Copy', 'Delete'])
              RawMenuRow(
                onPressed: () {},
                semanticLabel: label,
                builder: (context, states) => Text(label),
              ),
          ],
        ),
      ),
      const ['Rename', 'Copy', 'Delete'],
    ),
    'a select': (
      () => RawSelect<String>(
        options: const ['Hall', 'Garden', 'Terrace'],
        value: 'Hall',
        onChanged: (_) {},
        semanticLabel: 'Room',
        fieldBuilder: (context, field) => _button('Room', field.toggle),
        optionBuilder: (context, option, _) => Text(option),
      ),
      const ['Hall', 'Garden', 'Terrace'],
    ),
    'a combobox': (
      () => RawCombobox<String>(
        options: const ['Hall', 'Garden', 'Terrace'],
        onSelected: (_) {},
        semanticLabel: 'Room',
        fieldBuilder: (context, field) => RawTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          onEditingComplete: field.submit,
        ),
        optionBuilder: (context, option, _) => Text(option),
      ),
      const ['Hall', 'Garden', 'Terrace'],
    ),
  },
  typed: const {'a combobox': 'a'},
);
