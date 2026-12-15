// The fringes are where the plastic is loaded: a mouse loads every surface it
// rests on, where it is, and only the innermost; a press loads a key fully and
// a plate lightly; a chart's plot takes the pointer as any plate; a popup
// opens unloaded.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/stress.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

/// The surfaces inside [of] (or every surface), outermost first.
List<RenderPolariscopeSurface> _surfaces(WidgetTester tester, [Finder? of]) =>
    tester
        .renderObjectList<RenderPolariscopeSurface>(
          of == null
              ? find.byType(PolariscopeSurface)
              : find.descendant(
                  of: of,
                  matching: find.byType(PolariscopeSurface),
                ),
        )
        .toList();

/// A surface's loads: none on a print, which has no stress of its own.
List<PolariscopeLoad> _loadsOf(RenderPolariscopeSurface s) =>
    s.stress?.loads ?? const <PolariscopeLoad>[];

PolariscopeStress _stress(RenderPolariscopeSurface s) => s.stress!;

/// A load's rise, frame by frame.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// The surface whose box holds [at] and is smallest: the innermost.
RenderPolariscopeSurface _under(WidgetTester tester, Offset at) {
  final hits =
      [
        for (final s in _surfaces(tester))
          if ((s.localToGlobal(Offset.zero) & s.size).contains(at)) s,
      ]..sort(
        (a, b) => (a.size.width * a.size.height).compareTo(
          b.size.width * b.size.height,
        ),
      );
  expect(hits, isNotEmpty, reason: 'no surface at $at');
  return hits.first;
}

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _series = PolariscopeChartSeries(
  label: 'Focus',
  points: [
    PolariscopeChartPoint(0, 3),
    PolariscopeChartPoint(1, 4.5),
    PolariscopeChartPoint(2, 2),
    PolariscopeChartPoint(3, 5),
    PolariscopeChartPoint(4, 3.5),
  ],
);

/// Each surface a pointer can rest on, and where on it to rest (a fraction
/// of its box, clear of words).
final _cases = <String, (Widget, Alignment)>{
  'card': (
    const PolariscopeCard(child: SizedBox(width: 300, height: 120)),
    const Alignment(0.5, 0.5),
  ),
  'list group': (
    PolariscopeListGroup(
      header: 'Account',
      children: [PolariscopeListTile(title: const Text('Plan'), onTap: () {})],
    ),
    const Alignment(0.8, 0.4),
  ),
  'line chart': (
    const SizedBox(
      width: 400,
      child: PolariscopeLineChart(
        semanticLabel: 'Hours',
        categories: _days,
        series: [_series],
      ),
    ),
    const Alignment(0.33, -0.2),
  ),
  'bar chart': (
    const SizedBox(
      width: 400,
      child: PolariscopeBarChart(
        semanticLabel: 'Hours',
        categories: _days,
        series: [_series],
      ),
    ),
    const Alignment(-0.1, -0.6),
  ),
  'donut chart': (
    const PolariscopeDonutChart(
      semanticLabel: 'Hours',
      slices: [
        PolariscopePieSlice(label: 'Focus', value: 12),
        PolariscopePieSlice(label: 'Meetings', value: 8),
      ],
    ),
    const Alignment(0, -0.88),
  ),
  'gauge': (
    const PolariscopeGauge(value: 0.72, semanticLabel: 'Weekly goal'),
    const Alignment(0, 0.1),
  ),
  'heatmap': (
    SizedBox(
      width: 400,
      child: PolariscopeHeatmap(
        semanticLabel: 'Focus by hour',
        rowLabels: _days,
        columnLabels: const ['8', '9', '10'],
        values: [
          for (var d = 0; d < 5; d++) [1.0 * d, 2, 3],
        ],
      ),
    ),
    const Alignment(0.6, 0.2),
  ),
  'meter': (
    const SizedBox(
      width: 300,
      child: PolariscopeMeter(value: 0.6, semanticLabel: 'Storage'),
    ),
    const Alignment(0.6, 0),
  ),
  'progress bar': (
    const SizedBox(width: 300, child: PolariscopeProgressBar(value: 0.5)),
    const Alignment(0.6, 0),
  ),
  'tag': (const PolariscopeTag(label: 'Due today'), const Alignment(0.9, 0)),
  'chat bubble': (
    const SizedBox(
      width: 300,
      child: PolariscopeChatBubble(
        side: PolariscopeChatSide.incoming,
        text: 'The proofs are in.',
      ),
    ),
    // An incoming bubble keeps to the start, as wide as its words.
    const Alignment(-0.88, -0.3),
  ),
  'dialog': (
    const PolariscopeDialog(
      title: Text('Discard changes?'),
      content: Text('Your edits will be lost.'),
    ),
    const Alignment(0.8, 0.9),
  ),
  'menu': (
    const PolariscopeMenuSurface(child: SizedBox(height: 120)),
    const Alignment(0.5, 0.5),
  ),
};

void main() {
  for (final MapEntry(key: name, value: (widget, where)) in _cases.entries) {
    testWidgets('a mouse loads the $name where it rests, and the load follows '
        'it', (tester) async {
      await tester.pumpWidget(host(widget));
      await tester.pumpAndSettle();
      final whole = tester.getRect(find.byWidget(widget));
      final at = where.withinRect(whole);
      final surface = _under(tester, at);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(at);
      await _frames(tester);
      final local = surface.globalToLocal(at);
      expect(_stress(surface).loads, isNotEmpty, reason: name);
      final load = _stress(surface).loads.first;
      expect((load.position - local).distance, lessThan(1), reason: name);
      expect(load.force, closeTo(0.15, 0.002), reason: name);
      expect(load.tip, isFalse, reason: name);
      // Every other surface under the mouse leaves it be.
      for (final s in _surfaces(tester)) {
        if (!identical(s, surface)) {
          expect(_stress(s).loads, isEmpty, reason: '$name: an outer surface');
        }
      }
      // It follows the mouse.
      await mouse.moveBy(const Offset(-6, 2));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        (_stress(surface).loads.first.position - (local + const Offset(-6, 2)))
            .distance,
        lessThan(1),
        reason: name,
      );
      // It relaxes when the mouse leaves.
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(_stress(surface).loads, isEmpty, reason: name);
    });
  }

  testWidgets('a key on a plate takes the mouse, not the plate under it', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        PolariscopeCard(
          child: SizedBox(
            width: 300,
            height: 120,
            child: Center(
              child: PolariscopeButton(
                onPressed: () {},
                child: const Text('Start'),
              ),
            ),
          ),
        ),
      ),
    );
    final card = _surfaces(tester, find.byType(PolariscopeCard)).first;
    final key = _surfaces(tester, find.byType(PolariscopeButton)).first;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Start')));
    await _frames(tester);
    expect(_stress(key).loads, isNotEmpty);
    expect(_stress(card).loads, isEmpty);
    // Off the key, on the plate: the plate takes it and the key lets go.
    await mouse.moveTo(
      tester.getTopLeft(find.byType(PolariscopeCard)) + const Offset(30, 30),
    );
    await tester.pumpAndSettle();
    expect(_stress(card).loads, isNotEmpty);
    expect(_stress(key).loads, isEmpty);
  });

  testWidgets(
    'a press loads a key and a plate fully, with a resting mouse\'s field',
    (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeCard(
            child: SizedBox(
              width: 300,
              height: 120,
              child: Align(
                alignment: Alignment.bottomRight,
                child: PolariscopeButton(
                  onPressed: () {},
                  child: const Text('Start'),
                ),
              ),
            ),
          ),
        ),
      );
      final card = _surfaces(tester, find.byType(PolariscopeCard)).first;
      final key = _surfaces(tester, find.byType(PolariscopeButton)).first;
      final onCard = await tester.startGesture(
        tester.getTopLeft(find.byType(PolariscopeCard)) + const Offset(40, 40),
      );
      await _frames(tester);
      final plate = _stress(card).loads.single;
      expect(plate.force, closeTo(kPolariscopePress, 0.01));
      expect(plate.tip, isFalse);
      expect(plate.core, lessThanOrEqualTo(0.85 * 14 + 0.01));
      await onCard.up();
      await tester.pumpAndSettle();
      final onKey = await tester.startGesture(
        tester.getCenter(find.text('Start')),
      );
      await _frames(tester);
      expect(_stress(key).loads.single.force, closeTo(kPolariscopePress, 0.01));
      expect(_stress(card).loads, isEmpty);
      await onKey.cancel();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a chart loads where the pointer is, and a value picked by the '
      'keys where it stands', (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 400,
          child: PolariscopeLineChart(
            semanticLabel: 'Hours',
            categories: _days,
            series: [_series],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final chart = find.byType(PolariscopeLineChart);
    final plot = _surfaces(tester, chart).first;
    final box = plot.localToGlobal(Offset.zero) & plot.size;
    // Between two values, so a pick would snap away from the pointer.
    final at = Offset(box.left + box.width * 0.37, box.top + box.height * 0.3);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(at);
    await _frames(tester);
    final resting = _stress(plot).loads;
    expect(resting, hasLength(1), reason: 'a resting mouse');
    expect(resting.single.force, closeTo(0.15, 0.002));
    expect(
      (resting.single.position - plot.globalToLocal(at)).distance,
      lessThan(1),
    );
    await mouse.down(at);
    await _frames(tester);
    final loads = _stress(plot).loads;
    expect(loads, hasLength(1));
    expect(loads.single.tip, isFalse);
    expect(loads.single.force, closeTo(kPolariscopePress, 0.03));
    expect(
      (loads.single.position - plot.globalToLocal(at)).distance,
      lessThan(1),
    );
    await mouse.up();
    await mouse.moveTo(const Offset(1, 1));
    await tester.pumpAndSettle();
    // The keys pick a value: the plot presses there.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final plate = tester
        .widgetList<PolariscopeSurface>(
          find.descendant(of: chart, matching: find.byType(PolariscopeSurface)),
        )
        .first;
    expect(plate.mould.loads, hasLength(1));
  });

  group('a popup opens unloaded', () {
    Future<void> expectUnloaded(WidgetTester tester, String what) async {
      // Every frame of the opening, not only the last.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 25));
        for (final s in _surfaces(tester)) {
          expect(
            _loadsOf(s),
            isEmpty,
            reason: '$what, frame $i: a load nothing put there',
          );
        }
      }
      await tester.pumpAndSettle();
    }

    testWidgets('a dialog', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => PolariscopeButton(
              onPressed: () => showPolariscopeDialog<void>(
                context: context,
                builder: (context) =>
                    const PolariscopeDialog(title: Text('Discard changes?')),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await expectUnloaded(tester, 'dialog');
      expect(find.text('Discard changes?'), findsOneWidget);
    });

    testWidgets('a menu, a popover and a toast', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PolariscopeSelect<String>(
                  label: 'Project',
                  value: 'a',
                  onChanged: (_) {},
                  items: const [
                    PolariscopeSelectItem(value: 'a', label: 'Atlas'),
                    PolariscopeSelectItem(value: 'b', label: 'Kiln'),
                  ],
                ),
                PolariscopePopover(
                  semanticLabel: 'Filters',
                  builder: (context, anchor) => PolariscopeButton(
                    onPressed: anchor.toggle,
                    child: const Text('Filters'),
                  ),
                  content: (context, close) => const Text('Only open tasks'),
                ),
                PolariscopeButton(
                  onPressed: () =>
                      showPolariscopeToast(context, const Text('Saved')),
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      );
      for (final (open, shows) in [
        ('Atlas', 'Kiln'),
        ('Filters', 'Only open tasks'),
        ('Save', 'Saved'),
      ]) {
        // Opened from the keyboard: no pointer anywhere.
        Focus.of(tester.element(find.text(open))).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await expectUnloaded(tester, open);
        expect(find.text(shows), findsWidgets, reason: open);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
    });
  });
}
