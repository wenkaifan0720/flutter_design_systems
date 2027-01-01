// testOpensHeard on a dialog, a sheet and a popover drawn here.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/opens_heard.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

Widget _button(String label, VoidCallback onPressed) => RawButton(
  onPressed: onPressed,
  minimumSize: const Size(80, 40),
  builder: (context, states, _) => Text(label),
);

Widget _opener(void Function(BuildContext context) open) =>
    Builder(builder: (context) => _button('Open', () => open(context)));

Widget _page(String title) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(header: true, child: Text(title)),
      const Text('Leave it at the side door.'),
    ],
  ),
);

void main() => testOpensHeard(
  app: _app,
  opens: {
    'a dialog with a heading': (
      () => _opener(
        (context) => unawaited(
          Navigator.of(context).push(
            RawModalDialogRoute<void>(
              builder: (context, details) => _page('Delivery note'),
            ),
          ),
        ),
      ),
      'Delivery note',
    ),
    'a dialog with a name and a button': (
      () => _opener(
        (context) => unawaited(
          Navigator.of(context).push(
            RawModalDialogRoute<void>(
              semanticLabel: 'Delivery note',
              builder: (context, details) =>
                  Center(child: _button('Done', details.close)),
            ),
          ),
        ),
      ),
      'Delivery note',
    ),
    'a sheet': (
      () => _opener(
        (context) => unawaited(
          Navigator.of(context).push(
            RawBottomSheetRoute<void>(
              barrierLabel: 'Close',
              builder: (context, details) => _page('Delivery note'),
            ),
          ),
        ),
      ),
      'Delivery note',
    ),
    'a popover': (
      () => RawPopover(
        semanticLabel: 'Sharing',
        anchorBuilder: (context, anchor) => _button('Share', anchor.toggle),
        overlayBuilder: (context, info) => const Text('Only you can see it.'),
      ),
      'Sharing',
    ),
  },
);
