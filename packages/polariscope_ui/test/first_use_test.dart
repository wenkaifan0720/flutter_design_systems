// What an app on the web draws once, unseen, after its first picture stands, so
// that a first touch doesn't wait for it.
@Tags(['alone'])
library;

import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/first_use.dart';
import 'package:polariscope_ui/src/material/program.dart';

void main() {
  setUpAll(() async {
    programAsset = 'shaders/polariscope.frag';
    await PolariscopeMaterial.load();
    expect(PolariscopeMaterial.isLoaded, isTrue);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('each piece is drawn too faint to be seen, and it ends', (
      tester,
    ) async {
      PolariscopeFirstUse.isOn = true;
      addTearDown(() => PolariscopeFirstUse.isOn = false);
      final boundary = GlobalKey();
      Future<Uint8List> seen() async => (await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = await image.toByteData();
        image.dispose();
        return data!.buffer.asUint8List();
      }))!;

      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: const PolariscopeApp(home: Center(child: Text('Today'))),
        ),
      );
      final page = await seen();
      final over = find.descendant(
        of: find.byType(PolariscopeFirstUse),
        matching: find.byType(ExcludeSemantics),
      );
      var frames = 0, began = false;
      for (; frames < 200; frames++) {
        await tester.pump(const Duration(milliseconds: 16));
        final draws = over.evaluate().isNotEmpty;
        if (began && !draws) break;
        began = began || draws;
        if (!draws) continue;
        final now = await seen();
        var apart = 0;
        for (var i = 0; i < page.length; i++) {
          final by = (now[i] - page[i]).abs();
          if (by > apart) apart = by;
        }
        expect(apart, lessThanOrEqualTo(4), reason: 'frame $frames');
      }
      expect(began, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 16));
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('the program has frames of its own before the page shows', (
    tester,
  ) async {
    var painted = false;
    final shown = CustomPaint(
      size: const Size.square(20),
      painter: _Tells(() => painted = true),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PolariscopeOpening(
          enabled: true,
          child: Column(children: [const Text('Today'), shown]),
        ),
      ),
    );
    expect(find.text('Today'), findsOne, reason: 'it is laid out');
    var frames = 1;
    for (; !painted && frames < 20; frames++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(frames, inInclusiveRange(3, 6));
    await tester.pump();
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });

  testWidgets('without it the page shows at once', (tester) async {
    var painted = false;
    await tester.pumpWidget(
      PolariscopeOpening(
        enabled: false,
        child: CustomPaint(painter: _Tells(() => painted = true)),
      ),
    );
    expect(painted, isTrue);
  });
}

class _Tells extends CustomPainter {
  const _Tells(this.painted);

  final VoidCallback painted;

  @override
  void paint(Canvas canvas, Size size) => painted();

  @override
  bool shouldRepaint(_Tells old) => false;
}
