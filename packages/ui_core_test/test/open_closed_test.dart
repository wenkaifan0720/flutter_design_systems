// testOpenAndClosed on a popover and a dialog drawn here.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/open_closed.dart';

Widget _button(String label, VoidCallback onPressed, {bool? expanded}) =>
    RawButton(
      onPressed: onPressed,
      expanded: expanded,
      minimumSize: const Size(80, 40),
      builder: (context, states, _) => Text(label),
    );

class _Dialog extends StatefulWidget {
  const _Dialog();

  @override
  State<_Dialog> createState() => _DialogState();
}

class _DialogState extends State<_Dialog> {
  bool _open = false;

  Future<void> _show() async {
    setState(() => _open = true);
    await Navigator.of(context).push(
      RawModalRoute<void>(
        builder: (context, details) =>
            const Center(child: Text('Only you can see it.')),
      ),
    );
    if (mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) => RawOpener(
    isOpen: _open,
    child: _button('Details', () => unawaited(_show())),
  );
}

void main() => testOpenAndClosed(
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
    'a button that says it itself': () => RawPopover(
      anchorBuilder: (context, anchor) =>
          _button('More', anchor.toggle, expanded: anchor.isOpen),
      overlayBuilder: (context, info) => _button('Rename', () {}),
    ),
    'a button with the press of its popover': () => RawPopover(
      anchorBuilder: (context, anchor) => _button('More', anchor.toggle),
      overlayBuilder: (context, info) => _button('Rename', () {}),
    ),
    'a button in a RawOpener': () => RawPopover(
      anchorBuilder: (context, anchor) => RawOpener(
        isOpen: anchor.isOpen,
        child: _button('More', anchor.toggle),
      ),
      overlayBuilder: (context, info) => _button('Rename', () {}),
    ),
    'a button that opens a dialog': _Dialog.new,
  },
);
