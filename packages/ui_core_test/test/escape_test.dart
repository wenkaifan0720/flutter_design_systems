// testEscapeCloses on a popover, a menu and a dialog drawn here.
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

void main() => testEscapeCloses(
  app: (home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  ),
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
