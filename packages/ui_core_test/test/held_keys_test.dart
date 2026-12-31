// testHeldKeys on controls of ui_core.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/held_keys.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

const _face = SizedBox.square(dimension: 44);

void main() {
  testHeldKeys(
    app: _app,
    once: {
      'button': (act) => RawButton(
        onPressed: act,
        semanticLabel: 'Send',
        builder: (context, states, _) => _face,
      ),
      'control of its own': (act) => FocusableActionDetector(
        actions: {ActivateIntent: RawPressAction<ActivateIntent>(act)},
        child: _face,
      ),
      'button after another': (act) => Row(
        children: [
          RawButton(onPressed: () {}, builder: (context, states, _) => _face),
          RawButton(onPressed: act, builder: (context, states, _) => _face),
        ],
      ),
    },
    again: {
      'number field': (act) => RawNumberField(
        value: 2,
        semanticLabel: 'Guests',
        onChanged: (_) => act(),
        fieldBuilder: (context, field) => EditableText(
          controller: field.controller,
          focusNode: field.focusNode,
          style: const TextStyle(fontSize: 14),
          cursorColor: const Color(0xFF101010),
          backgroundCursorColor: const Color(0xFF888888),
        ),
        buttonBuilder: (context, button) => _face,
      ),
      'slider': (act) => RawValueHandle(
        value: 40,
        max: 100,
        divisions: 20,
        onChanged: (_) => act(),
        semanticLabel: 'Volume',
        builder: (context, states) => _face,
      ),
      // Flutter's own way, for a step that is meant to go on.
      'button that steps': (act) => FocusableActionDetector(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => act(),
          ),
        },
        child: _face,
      ),
    },
    keys: const {'button that steps': LogicalKeyboardKey.space},
  );
}
