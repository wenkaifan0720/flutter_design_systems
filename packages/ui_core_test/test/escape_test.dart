// testEscapeCloses on a popover, a menu and a dialog drawn here, and
// testFieldOpensAgain on a combobox and a tag input, and testEscapeClearsSearch on a text field.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/escape.dart';

Widget _button(String label, VoidCallback onPressed) => RawButton(
  onPressed: onPressed,
  minimumSize: const Size(80, 40),
  builder: (context, states, _) => Text(label),
);

Widget _opens({bool isMenu = false, bool takesFocus = true}) => RawPopover(
  arrowKeyNavigation: isMenu,
  focusOnOpen: takesFocus,
  anchorBuilder: (context, anchor) => _button('More', anchor.toggle),
  overlayBuilder: (context, info) => _button('Rename', () {}),
);

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

Widget _entry(BuildContext context, RawComboboxField field) => GestureDetector(
  onTap: field.focusNode.requestFocus,
  child: EditableText(
    controller: field.controller,
    focusNode: field.focusNode,
    style: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    cursorColor: const Color(0xFF101010),
    backgroundCursorColor: const Color(0xFF808080),
  ),
);

void main() {
  testEscapeClearsSearch(
    app: _app,
    field: (onChanged) =>
        RawEscapeClears(child: RawTextField(onChanged: onChanged)),
  );
  testFieldOpensAgain(
    app: _app,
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
  testEscapeCloses(
    app: _app,
    parts: {
      'a popover': _opens,
      'a menu': () => _opens(isMenu: true),
      'a popover that leaves the focus': () => _opens(takesFocus: false),
      'a dialog': () => Builder(
        builder: (context) => _button(
          'Details',
          () => unawaited(
            Navigator.of(context).push(
              RawModalRoute<void>(
                builder: (context, details) =>
                    const Center(child: Text('Only you can see it.')),
              ),
            ),
          ),
        ),
      ),
    },
  );
}
