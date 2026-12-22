import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/presence.dart';

void main() {
  setUpAll(loadGlass);

  var taps = 0;
  Widget page({required bool shown, bool group = false}) {
    Widget pane(String name, bool shown) => Glass(
      shown: shown,
      child: GestureDetector(
        onTap: () => taps++,
        child: SizedBox.square(dimension: 48, child: Text(name)),
      ),
    );
    final panes = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [pane('old', true), pane('new', shown)],
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Center(child: group ? GlassGroup(child: panes) : panes),
      ),
    );
  }

  for (final group in [false, true]) {
    final where = group ? 'in a group' : 'by itself';

    testWidgets(
      'glass that is not shown keeps its place and takes no part, $where',
      (t) async {
        final semantics = t.ensureSemantics();
        await t.pumpWidget(page(shown: false, group: group));
        expect(t.binding.hasScheduledFrame, isFalse);
        expect(t.getSize(find.text('new')), const Size(48, 48));
        expect(find.semantics.byLabel('new'), findsNothing);
        taps = 0;
        await t.tapAt(t.getCenter(find.text('new')));
        expect(taps, 0);
        semantics.dispose();
      },
    );

    testWidgets('glass comes and goes, and then rests, $where', (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(page(shown: false, group: group));
      await t.pumpWidget(page(shown: true, group: group));
      expect(find.semantics.byLabel('new'), findsOne);
      taps = 0;
      await t.tapAt(t.getCenter(find.text('new')));
      expect(taps, 1, reason: 'it can be used at once');
      await t.pump(const Duration(milliseconds: 100));
      expect(t.binding.hasScheduledFrame, isTrue);
      final came = await t.pumpAndSettle(const Duration(milliseconds: 16));
      expect(came * 16, lessThan(1500));
      await t.pumpWidget(page(shown: false, group: group));
      expect(find.semantics.byLabel('new'), findsNothing);
      await t.pumpAndSettle();
      expect(t.binding.hasScheduledFrame, isFalse);
      semantics.dispose();
    });
  }

  testWidgets('a change of mind starts from where the glass is', (t) async {
    final p = GlassPresence(const TestVSync(), shown: false);
    List<double> now() => [
      p.fade,
      p.far,
      p.over,
      p.clear,
      p.way,
      p.size,
      p.wide,
      p.high,
      p.lean,
    ];
    Future<void> pass(int ms) async {
      for (var i = 0; i < ms; i += 8) {
        await t.pump(const Duration(milliseconds: 8));
      }
    }

    p.go(shown: true);
    await pass(8);
    await pass(240);
    final before = now();
    p.go(shown: false);
    for (final (i, v) in now().indexed) {
      expect(v, before[i]);
    }
    await pass(8);
    for (final (i, v) in now().indexed) {
      expect(v, moreOrLessEquals(before[i], epsilon: .1));
    }
    await pass(1600);
    expect(p.gone, isTrue);
    expect(now(), [0, 0, moreOrLessEquals(.21), 0, 0, 0, 0, 0, 0]);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
    p.dispose();
  });
}
