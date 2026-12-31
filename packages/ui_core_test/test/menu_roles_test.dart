// testMenuRoles on a menu of actions and a select drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/menu_roles.dart';

Widget _button(String label, VoidCallback? onPressed) => RawButton(
  onPressed: onPressed,
  semanticLabel: label,
  minimumSize: const Size(80, 40),
  builder: (context, states, _) => Text(label),
);

void main() => testMenuRoles(
  app: (home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  ),
  actions: const {'a menu'},
  onPhones: const {'a menu', 'a select'},
  menus: {
    'a menu': (
      () => RawPopover(
        arrowKeyNavigation: true,
        semanticLabel: 'More',
        anchorBuilder: (context, anchor) => _button('More', anchor.toggle),
        overlayBuilder: (context, info) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final label in ['Rename', 'Copy'])
              RawMenuRow(
                onPressed: () {},
                semanticLabel: label,
                builder: (context, states) => Text(label),
              ),
          ],
        ),
      ),
      const ['Rename', 'Copy'],
    ),
    'a select': (
      () => RawSelect<String>(
        options: const ['Hall', 'Garden'],
        value: 'Hall',
        onChanged: (_) {},
        semanticLabel: 'Room',
        fieldBuilder: (context, field) => _button('Room', field.toggle),
        optionBuilder: (context, option, _) => Text(option),
      ),
      const ['Hall', 'Garden'],
    ),
  },
);
