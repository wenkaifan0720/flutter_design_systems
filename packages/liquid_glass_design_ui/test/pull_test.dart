import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;

import 'scene.dart';

// A finger can be taken away at any time: by the system, or because the app switches off what it holds.
void main() {
  final parts = <String, Widget Function(bool on)>{
    'switch': (on) => GlassSwitch(value: true, onChanged: on ? (_) {} : null),
    'slider': (on) => GlassSlider(value: .5, onChanged: on ? (_) {} : null),
    'segments': (on) => GlassSegmentedControl(
      value: 1,
      onChanged: on ? (_) {} : null,
      children: const {0: Text('a'), 1: Text('b'), 2: Text('c')},
    ),
    'tabs': (on) => SizedBox(
      height: 60,
      child: GlassChoice.tabs(
        count: 3,
        chosen: 1,
        onChosen: on ? (_) {} : null,
        itemBuilder: (_, i, _) => Center(child: Text('$i')),
      ),
    ),
  };
  LensMotion motion(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion;

  for (final MapEntry(key: name, value: part) in parts.entries) {
    Future<TestGesture> hold(WidgetTester t) async {
      await t.pumpWidget(
        stage(SizedBox(width: 300, child: Center(child: part(true)))),
      );
      final finger = await t.startGesture(
        t.getTopLeft(find.byType(LensPane)) + motion(t).rect.center,
      );
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(motion(t).rise, greaterThan(.9));
      return finger;
    }

    testWidgets(
      '$name: the lens sinks when the system takes the finger, and answers the next one',
      (t) async {
        final finger = await hold(t);
        await finger.cancel();
        await t.pumpAndSettle();
        expect(motion(t).rise, 0);
        final next = await hold(t);
        await next.up();
        await t.pumpAndSettle();
        expect(motion(t).rise, 0);
      },
    );

    testWidgets(
      '$name: the lens sinks when it is switched off under the finger',
      (t) async {
        final finger = await hold(t);
        await finger.moveBy(const Offset(5, 0));
        await t.pumpWidget(
          stage(SizedBox(width: 300, child: Center(child: part(false)))),
        );
        await t.pumpAndSettle();
        expect(motion(t).rise, 0);
        await finger.up();
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      },
    );

    testWidgets('$name: it goes from the page with the finger on it', (
      t,
    ) async {
      // A finger that hasn't moved may still be another's.
      for (final moved in [false, true]) {
        final finger = await hold(t);
        if (moved) await finger.moveBy(const Offset(5, 0));
        await t.pumpWidget(stage(const SizedBox(width: 300)));
        expect(t.takeException(), isNull);
        await finger.up();
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    });
  }

  testWidgets(
    'a slider that goes from the page under a finger tells the app nothing',
    (t) async {
      // The page is being built then, so an app that answers with a new state would fail.
      for (final (range, moved) in [
        (false, false),
        (false, true),
        (true, false),
        (true, true),
      ]) {
        var ends = 0;
        await t.pumpWidget(
          stage(
            SizedBox(
              width: 300,
              child: range
                  ? GlassRangeSlider(
                      values: const RawRangeValues(.5, .9),
                      onChanged: (_) {},
                      onChangeEnd: (_) => ends++,
                    )
                  : GlassSlider(
                      value: .5,
                      onChanged: (_) {},
                      onChangeEnd: (_) => ends++,
                    ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final finger = await t.startGesture(
          t.getCenter(find.byType(range ? GlassRangeSlider : GlassSlider)),
        );
        await t.pump(const Duration(milliseconds: 200));
        if (moved) await finger.moveBy(const Offset(20, 0));
        await t.pump();
        await t.pumpWidget(stage(const SizedBox(width: 300)));
        expect(t.takeException(), isNull);
        expect(ends, 0);
        await finger.up();
        await t.pumpAndSettle();
      }
    },
  );
}
