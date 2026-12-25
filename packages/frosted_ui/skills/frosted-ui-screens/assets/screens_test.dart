// Draws every screen at 360 and 1440 wide, in light and dark, left to right and
// right to left, with text at 100 % and 200 %. A screen that overflows or
// throws fails. The pictures are saved in build/screens/: look at them.
//
// Copy this file to test/screens_test.dart, list the app's screens, and run
// flutter test test/screens_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every screen by name, with sample data: long names, large figures, and an
/// empty list as a screen of its own.
final screens = <String, Widget Function()>{
  'replace_me': () => const Center(child: Text('List your screens here')),
};

void main() {
  setUpAll(frostedLoadFonts);

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final width in [360.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        for (final direction in TextDirection.values) {
          for (final scale in [1.0, 2.0]) {
            final picture =
                '${name}_${width.round()}_${brightness.name}_${direction.name}_'
                '${scale.round()}x';
            testWidgets(picture, (tester) async {
              tester.view.devicePixelRatio = 1;
              tester.view.physicalSize = Size(width, width < 600 ? 780 : 900);
              tester.platformDispatcher.textScaleFactorTestValue = scale;
              addTearDown(tester.view.reset);
              addTearDown(tester.platformDispatcher.clearAllTestValues);
              await tester.pumpWidget(_app(screen(), brightness, direction));
              await _rest(tester);
              await _save(tester, picture);
            });
          }
        }
      }
    }

    testWidgets('$name with the keyboard', (tester) async {
      await tester.pumpWidget(
        _app(screen(), Brightness.light, TextDirection.ltr),
      );
      await _rest(tester);
      final stops = <FocusNode>{};
      for (var i = 0; i < 200; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus;
        if (focus == null || focus is FocusScopeNode || !stops.add(focus)) {
          break;
        }
      }
      await _rest(tester);
      debugPrint('$name: Tab stops at ${stops.length} controls');
    });
  }
}

final _frame = GlobalKey();

Widget _app(Widget screen, Brightness brightness, TextDirection direction) =>
    RepaintBoundary(
      key: _frame,
      child: FrostedApp(
        debugShowCheckedModeBanner: false,
        brightness: brightness,
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: screen,
      ),
    );

/// Lets animations end. A loading sign never does, so this stops after 3 s.
Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 30 && tester.binding.hasScheduledFrame; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _save(WidgetTester tester, String name) =>
    tester.runAsync(() async {
      final frame = _frame.currentContext!.findRenderObject()!;
      final image = await (frame as RenderRepaintBoundary).toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('build/screens/$name.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
