// testClosing on popovers, a dialog and a list of mentions drawn here.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/closing.dart';

Widget _button(String label, VoidCallback onPressed) => RawButton(
  onPressed: onPressed,
  minimumSize: const Size(80, 40),
  builder: (context, states, _) => Text(label),
);

Widget _panel() => const ColoredBox(
  color: Color(0xFF205070),
  child: SizedBox(width: 160, height: 90, child: Center(child: Text('Rename'))),
);

Widget _opens({
  RawMotion? motion,
  Widget Function(RawPopoverInfo info, Widget child)? moved,
}) => RawPopover(
  motion: motion,
  anchorBuilder: (context, anchor) => _button('More', anchor.toggle),
  overlayBuilder: (context, info) => moved?.call(info, _panel()) ?? _panel(),
);

void main() => testClosing(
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
    'a popover that fades': () => _opens(
      moved: (info, child) =>
          FadeTransition(opacity: info.animation, child: child),
    ),
    'a popover that slides': () => _opens(
      moved: (info, child) => SlideTransition(
        position: info.animation.drive(
          Tween(begin: const Offset(0, -0.1), end: Offset.zero),
        ),
        child: child,
      ),
    ),
    'a popover without motion': () => _opens(motion: RawMotion.none),
    'a dialog': () => Builder(
      builder: (context) => _button(
        'Details',
        () => unawaited(
          Navigator.of(context).push(
            RawModalRoute<void>(
              builder: (context, details) => FadeTransition(
                opacity: details.animation,
                child: Center(child: _panel()),
              ),
            ),
          ),
        ),
      ),
    ),
    // It lies over its own field.
    'a list of mentions': () {
      final comment = RawMentionsController();
      addTearDown(comment.dispose);
      return RawMentions(
        motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
        triggers: const [
          RawMentionTrigger(
            '@',
            label: 'People',
            options: [RawMentionOption('Ada Lovelace')],
          ),
        ],
        optionBuilder: (context, option, states) =>
            SizedBox(height: 40, child: Text(option.title)),
        surfaceBuilder: (context, list) => SizedBox(
          width: 160,
          child: FadeTransition(
            opacity: RawMentions.placeOf(context)!.animation,
            child: ColoredBox(color: const Color(0xFF205070), child: list),
          ),
        ),
        child: SizedBox(
          height: 160,
          child: RawTextField(
            controller: comment,
            maxLines: null,
            expands: true,
            style: const TextStyle(color: Color(0xFF101010), fontSize: 14),
            cursorColor: const Color(0xFF101010),
          ),
        ),
      );
    },
  },
  typed: const {'a list of mentions': '@'},
);
