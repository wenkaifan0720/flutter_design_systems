// A press lands almost at once and a release eases out: the face sinks to
// 97% within about 60 ms of a finger going down (half of FrostedMotion.fast)
// and rises back over FrostedMotion.base (200 ms). FrostedMotion.still cuts
// both. The check and the switch, which fade under a finger, land and ease
// the same way.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

Widget _app(Widget child, {FrostedMotion motion = FrostedMotion.look}) =>
    FrostedApp(
      theme: FrostedThemeData(motion: motion),
      home: FrostedScaffold(scroll: false, body: Center(child: child)),
    );

Finder _face(Type part) => find
    .descendant(of: find.byType(part), matching: find.byType(FrostedGlass))
    .first;

double _opacityOver(WidgetTester t, Finder of) {
  final fades = find.ancestor(of: of, matching: find.byType(FadeTransition));
  var o = 1.0;
  for (final e in fades.evaluate()) {
    o *= (e.widget as FadeTransition).opacity.value;
  }
  return o;
}

void main() {
  testWidgets('a button sinks within 60 ms and rises over 200 ms', (t) async {
    await t.pumpWidget(
      _app(FrostedButton(onPressed: () {}, child: const Text('Save'))),
    );
    await t.pumpAndSettle();
    final rest = t.getRect(_face(FrostedButton)).width;
    final g = await t.startGesture(t.getCenter(find.text('Save')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    final down = t.getRect(_face(FrostedButton)).width;
    expect(down / rest, closeTo(.97, .0015), reason: 'landed at 60 ms');
    // Held past ui_core's least press (kPressTimeout), then let go.
    await t.pump(const Duration(milliseconds: 90));
    await g.up();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    final rising = t.getRect(_face(FrostedButton)).width;
    expect(rising / rest, lessThan(.999), reason: 'still easing out at 100 ms');
    expect(rising / rest, greaterThan(.9705));
    await t.pump(const Duration(milliseconds: 110));
    expect(t.getRect(_face(FrostedButton)).width, closeTo(rest, .01));
    await t.pumpAndSettle();
  });

  testWidgets('FrostedMotion.still cuts the press and the release', (t) async {
    await t.pumpWidget(
      _app(
        FrostedButton(onPressed: () {}, child: const Text('Save')),
        motion: FrostedMotion.still,
      ),
    );
    await t.pumpAndSettle();
    final rest = t.getRect(_face(FrostedButton)).width;
    final g = await t.startGesture(t.getCenter(find.text('Save')));
    await t.pump();
    await t.pump();
    expect(t.getRect(_face(FrostedButton)).width / rest, closeTo(.97, .0005));
    await t.pump(const Duration(milliseconds: 150));
    await g.up();
    await t.pump();
    await t.pump();
    expect(t.getRect(_face(FrostedButton)).width, closeTo(rest, .01));
  });

  testWidgets('a check fades under a finger within 60 ms, back over 200 ms', (
    t,
  ) async {
    await t.pumpWidget(
      _app(
        FrostedCheckbox(value: false, semanticLabel: 'Done', onChanged: (_) {}),
      ),
    );
    await t.pumpAndSettle();
    final face = _face(FrostedCheckbox);
    final g = await t.startGesture(t.getCenter(face));
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(_opacityOver(t, face), closeTo(.7, .01), reason: 'landed at 60 ms');
    await g.cancel();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(_opacityOver(t, face), lessThan(.995), reason: 'still easing out');
    await t.pumpAndSettle();
    expect(_opacityOver(t, face), closeTo(1, .001));
  });
}
