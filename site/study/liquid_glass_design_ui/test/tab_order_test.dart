import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// A page scrolls under its bars as Tab walks down it. Shift+Tab goes the same way back, whatever has gone under a bar by then.
void main() {
  setUpAll(() {
    final roboto = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      roboto.addFont(File('assets/fonts/Roboto-$weight.ttf').readAsBytes().then(ByteData.sublistView));
    }
    return roboto.load();
  });

  for (final (name, platform, size) in const [
    ('a phone', TargetPlatform.iOS, Size(402, 874)),
    ('an upright iPad', TargetPlatform.iOS, Size(834, 1112)),
    ('an iPad on its side', TargetPlatform.iOS, Size(1024, 768)),
    ('a low window on a desktop', TargetPlatform.macOS, Size(1100, 640)),
  ]) {
    for (final (place, task) in const [(Place.today, false), (Place.tasks, true), (Place.time, false), (Place.projects, false)]) {
      testWidgets('on $name, ${task ? 'a task' : place.name}: Shift+Tab walks back what Tab walked', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final settings = StintSettings(const StintLaunch());
        addTearDown(settings.dispose);
        await tester.pumpWidget(
          StintLiquidGlassDesign(
            launch: StintLaunch(place: place, detail: task).sharing(settings),
            repository: StintRepository(clock: () => studyMorning),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        Future<FocusNode> step({bool back = false}) async {
          if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pump(const Duration(milliseconds: 50));
          return FocusManager.instance.primaryFocus!;
        }

        final stops = <FocusNode>[];
        for (var node = await step(); !stops.contains(node); node = await step()) {
          stops.add(node);
          expect(stops.length, lessThan(300), reason: 'Tab never came round');
        }
        expect(stops.length, greaterThan(5));
        // Tab came round to the first stop: Shift+Tab goes from there to the last, and on up to the first again.
        expect(FocusManager.instance.primaryFocus, stops.first);
        final back = [for (var i = 0; i < stops.length; i++) stops.indexOf(await step(back: true))];
        expect(back, [for (var i = stops.length - 1; i >= 0; i--) i]);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }, variant: TargetPlatformVariant.only(platform));
    }
  }
}
