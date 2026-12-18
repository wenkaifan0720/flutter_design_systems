// The effect follows the pointer: every item inside a composite part is a
// piece of the plastic under load (no flat tint, no plain disc), and a drag
// carries the load and lets it relax when it ends.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/item.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/selection.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);
final _today = DateTime(2026, 12, 13);

typedef _Row = ({String name, int hours});

class _Node {
  const _Node(this.name, [this.children = const []]);
  final String name;
  final List<_Node> children;
}

Iterable<RenderPolariscopeSurface> _surfaces(WidgetTester tester) => tester
    .renderObjectList<RenderPolariscopeSurface>(find.byType(PolariscopeSurface))
    .where((s) => s.attached && s.hasSize);

Rect _rectOf(RenderBox b) => b.localToGlobal(Offset.zero) & b.size;

/// The innermost surface under [at] that takes loads.
RenderPolariscopeSurface _under(WidgetTester tester, Offset at) {
  final hits =
      [
        for (final s in _surfaces(tester))
          if (s.stress != null && _rectOf(s).contains(at)) s,
      ]..sort(
        (a, b) => (a.size.width * a.size.height).compareTo(
          b.size.width * b.size.height,
        ),
      );
  expect(hits, isNotEmpty, reason: 'no plastic at $at');
  return hits.first;
}

/// The surfaces of the moulded items on screen.
Set<RenderPolariscopeSurface> _items(WidgetTester tester) => tester
    .renderObjectList<RenderPolariscopeSurface>(
      find.descendant(
        of: find.byType(MouldedItem),
        matching: find.byType(PolariscopeSurface),
      ),
    )
    .where((s) => s.stress != null)
    .toSet();

/// Every flat fill on screen: a coloured box, a decorated box with a colour,
/// a border or a round shape, a nested box with a fill.
Set<String> _fills(WidgetTester tester) {
  final out = <String>{};
  for (final ro in tester.allRenderObjects) {
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) continue;
    final r = _rectOf(ro);
    final at =
        '${r.left.round()},${r.top.round()} '
        '${r.width.round()}x${r.height.round()}';
    if (ro is RenderNestedBox && ro.color != null) {
      out.add('a nested fill ${ro.color} at $at');
    }
    if (ro is RenderDecoratedBox) {
      final d = ro.decoration;
      if (d is BoxDecoration &&
          ((d.color?.a ?? 0) > 0 ||
              d.border != null ||
              d.shape == BoxShape.circle)) {
        out.add('a box ${d.color} ${d.shape} ${d.border} at $at');
      }
    }
    if (ro.runtimeType.toString() == '_RenderColoredBox') {
      out.add('a coloured box at $at');
    }
  }
  return out;
}

Future<void> _frames(WidgetTester tester, [int n = 20]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  return mouse;
}

/// The pointer's one load on [s] at [at], of [force] and [core]: the
/// resting load's soft field, never a fingertip's.
void _expectLoad(
  RenderPolariscopeSurface s,
  Offset at,
  double force,
  double core,
  String what,
) {
  final local = s.globalToLocal(at);
  final loads = s.stress!.loads;
  expect(loads, hasLength(1), reason: '$what: loads $loads');
  final l = loads.single;
  expect(l.tip, isFalse, reason: '$what: a fingertip');
  expect(
    (l.position - local).distance,
    lessThan(0.5),
    reason: '$what: the load at ${l.position}, the pointer at $local',
  );
  expect(l.force, closeTo(force, 0.03), reason: '$what: force');
  expect(l.core, closeTo(core, 0.01), reason: '$what: core');
}

/// Hovers [item]'s centre (moved off it by [nudge]) and presses it with the
/// mouse. Resting, the mouse loads the item's own plastic lightly where it
/// is, and nothing else; pressed, the same load rises to a press's there,
/// and released it eases back to the resting load. No flat fill shows up for
/// any state.
Future<void> _hoverAndPress(
  WidgetTester tester,
  Finder item,
  String what, {
  Offset nudge = const Offset(6, 2),
  bool own = true,
}) async {
  final mouse = await _mouse(tester);
  await mouse.moveTo(const Offset(1, 1));
  await _frames(tester);
  final rest = _fills(tester);
  final at = tester.getCenter(item) + nudge;
  await mouse.moveTo(at);
  await _frames(tester);
  final s = _under(tester, at);
  if (own) {
    expect(_items(tester), contains(s), reason: '$what: not its own plastic');
  }
  for (final o in _surfaces(tester)) {
    final loads = o.stress?.loads ?? const <PolariscopeLoad>[];
    if (!identical(o, s)) {
      expect(loads, isEmpty, reason: '$what hovered: a load on another part');
      continue;
    }
    expect(loads, hasLength(1), reason: '$what hovered: no resting load');
    final l = loads.single;
    expect(l.tip, isFalse, reason: '$what hovered: a fingertip');
    expect(l.force, closeTo(0.15, 0.002), reason: '$what hovered: force');
    expect(
      (l.position - s.globalToLocal(at)).distance,
      lessThan(0.5),
      reason: '$what hovered: where',
    );
  }
  expect(_fills(tester).difference(rest), isEmpty, reason: '$what hovered');
  final core = s.stress!.loads.single.core;
  await mouse.down(at);
  await _frames(tester);
  _expectLoad(_under(tester, at), at, kPolariscopePress, core, '$what pressed');
  expect(_fills(tester).difference(rest), isEmpty, reason: '$what pressed');
  await mouse.up();
  await _frames(tester, 40);
  // Back to the resting load, unless the press closed the part (a menu).
  if (s.attached && s.stress!.loads.isNotEmpty) {
    _expectLoad(s, at, kPolariscopeHover, core, '$what released');
  }
  await mouse.removePointer();
  await _frames(tester);
}

/// Drags from [from] by [step] [n] times: every frame the load on the
/// plastic under the pointer is where the pointer is. After the release
/// it relaxes: still there at 60 ms, gone by 320 ms.
Future<void> _drag(
  WidgetTester tester,
  Offset from,
  Offset step,
  String what, {
  int n = 6,
  int skip = 1,
  RenderPolariscopeSurface Function()? surface,
  double slack = 0.5,
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final g = await tester.startGesture(from, kind: kind);
  await _frames(tester, 3);
  var at = from;
  RenderPolariscopeSurface? held;
  for (var i = 0; i < n; i++) {
    at += step;
    await g.moveTo(at);
    await tester.pump(const Duration(milliseconds: 16));
    if (i < skip) continue; // past the touch slop
    final s = surface?.call() ?? _under(tester, at);
    held = s;
    final loads = s.stress!.loads;
    expect(loads, isNotEmpty, reason: '$what, step $i: no load');
    final local = s.globalToLocal(at);
    final near = loads
        .map((l) => (l.position - local).distance)
        .reduce((a, b) => a < b ? a : b);
    expect(
      near,
      lessThan(slack),
      reason:
          '$what, step $i: the load ${loads.first.position}, '
          'the pointer $local',
    );
  }
  // Lift the pointer off the part first: a mouse resting on it loads it.
  final core = held!.stress!.loads.isEmpty
      ? null
      : held.stress!.loads.first.core;
  await g.up();
  if (kind == PointerDeviceKind.mouse) await g.moveTo(Offset.zero);
  await _frames(tester, 4);
  final s = held;
  if (s.attached) {
    // The load relaxes in place: the same field, easing out.
    final loads = s.stress!.loads;
    expect(loads, isNotEmpty, reason: '$what: the load vanished, not relaxing');
    expect(
      loads.first.force,
      inExclusiveRange(0.05, kPolariscopePress * 0.75),
      reason: '$what: not relaxing',
    );
    expect(loads.first.tip, isFalse, reason: '$what: a fingertip');
    if (core != null) {
      expect(loads.first.core, closeTo(core, 0.01), reason: '$what: core');
    }
    await _frames(tester, 17);
    // A lifted row lands and goes before that, its load with it.
    if (s.attached) {
      expect(
        s.stress!.loads,
        isEmpty,
        reason: '$what: still loaded 340 ms after the release',
      );
    }
  }
  await tester.pumpAndSettle();
}

void main() {
  group('an item in a part is plastic under the pointer', () {
    testWidgets('a menu row', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeMenu(
            entries: [
              PolariscopeMenuEntry(label: 'Duplicate', onPressed: () {}),
              PolariscopeMenuEntry(label: 'Archive', onPressed: () {}),
            ],
            builder: (context, anchor) => PolariscopeButton(
              onPressed: anchor.toggle,
              child: const Text('More'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 400));
      await _hoverAndPress(tester, find.text('Archive'), 'menu row');
    });

    testWidgets('a select option, the chosen one printed', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: PolariscopeSelect<String>(
              label: 'Assignee',
              value: 'noor',
              onChanged: (_) {},
              items: const [
                PolariscopeSelectItem(value: 'maya', label: 'Maya Reed'),
                PolariscopeSelectItem(value: 'sam', label: 'Sam Okafor'),
                PolariscopeSelectItem(value: 'noor', label: 'Noor Haddad'),
              ],
            ),
          ),
          day: true,
        ),
      );
      await tester.tap(find.byType(PolariscopeSelect<String>));
      await tester.pump(const Duration(milliseconds: 400));
      // The chosen row is printed in the key ink, its own plastic.
      final chosen = tester.getRect(find.text('Noor Haddad').last);
      final prints = tester
          .renderObjectList<RenderBox>(
            find.descendant(
              of: find.byType(MouldedItem),
              matching: find.byType(SelectionPrint),
            ),
          )
          .where((b) => _rectOf(b).contains(chosen.center));
      expect(prints, hasLength(1));
      await _hoverAndPress(tester, find.text('Sam Okafor'), 'select option');
    });

    testWidgets('a menu bar entry, and its menu printed while open', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeMenuBar(
            menus: [
              PolariscopeMenuEntry(
                label: 'File',
                children: [
                  PolariscopeMenuEntry(label: 'New task', onPressed: () {}),
                ],
              ),
              PolariscopeMenuEntry(
                label: 'Edit',
                children: [
                  PolariscopeMenuEntry(label: 'Undo', onPressed: () {}),
                ],
              ),
            ],
          ),
        ),
      );
      await _hoverAndPress(tester, find.text('Edit'), 'menu bar entry');
    });

    testWidgets('an action sheet row', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => PolariscopeButton(
              onPressed: () => showPolariscopeActionSheet(
                context: context,
                title: const Text('Field guide'),
                actions: [
                  PolariscopeSheetAction('Archive', onPressed: () {}),
                  PolariscopeSheetAction('Share', onPressed: () {}),
                ],
              ),
              child: const Text('Actions'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Actions'));
      await tester.pumpAndSettle();
      await _hoverAndPress(tester, find.text('Share'), 'action sheet row');
    });

    testWidgets('a list row', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: PolariscopeListGroup(
              children: [
                PolariscopeListTile(title: const Text('Inbox'), onTap: () {}),
                PolariscopeListTile(title: const Text('Later'), onTap: () {}),
              ],
            ),
          ),
          day: true,
        ),
      );
      await _hoverAndPress(tester, find.text('Later'), 'list row');
    });

    testWidgets('a table row and a heading that sorts', (tester) async {
      final table = PolariscopeDataTableController<_Row>(
        rows: const [
          (name: 'Northwind', hours: 12),
          (name: 'Contoso', hours: 3),
        ],
        rowKey: (r) => r.name,
        columns: [
          PolariscopeDataColumn(
            id: 'name',
            label: 'Client',
            sortKey: (r) => r.name,
          ),
          PolariscopeDataColumn(
            id: 'hours',
            label: 'Hours',
            numeric: true,
            sortKey: (r) => r.hours,
          ),
        ],
      );
      addTearDown(table.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 420,
            child: PolariscopeDataTable<_Row>(
              controller: table,
              cellBuilder: (context, r, c) =>
                  Text(c.id == 'name' ? r.name : '${r.hours}'),
            ),
          ),
        ),
      );
      await _hoverAndPress(tester, find.text('Contoso'), 'table row');
      await _hoverAndPress(
        tester,
        find.text('Client'),
        'heading',
        nudge: const Offset(2, 0),
      );
    });

    testWidgets('a tree node', (tester) async {
      final tree = PolariscopeTreeController<_Node>(
        roots: const [
          _Node('Northwind', [_Node('Brand refresh')]),
          _Node('Contoso'),
        ],
        childrenOf: (n) => n.children,
      );
      addTearDown(tree.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: PolariscopeTree<_Node>(
              controller: tree,
              labelOf: (n) => n.name,
            ),
          ),
        ),
      );
      await _hoverAndPress(tester, find.text('Contoso'), 'tree node');
    });

    testWidgets('a breadcrumb crumb', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeBreadcrumb(
            crumbs: [
              PolariscopeCrumb(label: 'Projects', onPressed: () {}),
              const PolariscopeCrumb(label: 'Field guide'),
            ],
          ),
        ),
      );
      await _hoverAndPress(
        tester,
        find.text('Projects'),
        'crumb',
        nudge: const Offset(4, 0),
      );
    });

    testWidgets('a calendar day: round plastic, no disc of tint', (
      tester,
    ) async {
      for (final day in [false, true]) {
        await tester.pumpWidget(
          host(
            PolariscopeCalendar(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              selectedDate: DateTime(2026, 12, 20),
              onDateChanged: (_) {},
            ),
            day: day,
          ),
        );
        await _hoverAndPress(
          tester,
          find.text('17'),
          'day 17',
          nudge: const Offset(3, 3),
        );
        // Today is a dot under the number (hover_load_test.dart), never a
        // ring round the day.
        final today = tester.getCenter(find.text('13'));
        expect(
          _surfaces(tester).where(
            (s) =>
                s.mould.shape == MouldShape.ring && _rectOf(s).contains(today),
          ),
          isEmpty,
        );
        expect(_fills(tester).where((f) => f.contains('circle')), isEmpty);
      }
    });

    testWidgets('a range is a moulded strip, its preview half as stressed', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeCalendar.range(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onRangeChanged: (_) {},
          ),
        ),
      );
      // The day's share of the strip: the strip piece drawn round its centre
      // (each day's piece runs on past it, out of sight).
      Iterable<RenderPolariscopeSurface> band(String day) {
        final c = tester.getCenter(find.text(day));
        return _surfaces(tester).where(
          (s) =>
              s.stress == null &&
              s.mould.shape == MouldShape.part &&
              s.mould.print == null &&
              s.mould.residual > 0 &&
              (_rectOf(s).center.dx - c.dx).abs() < 2 &&
              _rectOf(s).contains(c) &&
              s.size.height < 40,
        );
      }

      final rest = _fills(tester);
      await tester.tap(find.text('8'));
      await tester.pump();
      // The end not yet picked: the pointer over 12 previews the span.
      final mouse = await _mouse(tester);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('12')));
      await _frames(tester);
      expect(band('10').single.mould.residual, 0.5);
      await tester.tap(find.text('12'));
      await _frames(tester);
      expect(band('10').single.mould.residual, 1);
      expect(_fills(tester).difference(rest), isEmpty);
    });

    testWidgets('a segmented track takes the pointer where it is', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeSegmentedButton<int>(
            options: const [
              PolariscopeToggleOption(value: 0, label: 'Day'),
              PolariscopeToggleOption(value: 1, label: 'Week'),
            ],
            value: 0,
            onChanged: (_) {},
          ),
        ),
      );
      await _hoverAndPress(tester, find.text('Week'), 'segment', own: false);
    });

    testWidgets('a key takes the press where it is pressed', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeButton(onPressed: () {}, child: const Text('Add entry')),
        ),
      );
      final key = find.byType(PolariscopeButton);
      await _hoverAndPress(
        tester,
        key,
        'button',
        nudge: const Offset(30, 2),
        own: false,
      );
    });
  });

  group('a drag carries the load', () {
    testWidgets('a ruler', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeRulerPicker(
                value: 70,
                min: 30,
                max: 160,
                semanticLabel: 'Weight',
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      final strip = _surfaces(tester)
          .where((s) => s.stress != null)
          .reduce((a, b) => a.size.width > b.size.width ? a : b);
      await _drag(
        tester,
        _rectOf(strip).center,
        const Offset(-12, 0),
        'ruler',
        surface: () => strip,
        kind: PointerDeviceKind.mouse,
      );
    });

    testWidgets('a dial', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeDialPicker(
            value: 40,
            semanticLabel: 'Volume',
            onChanged: (_) {},
          ),
        ),
      );
      final ring = _surfaces(tester)
          .firstWhere((s) => s.mould.shape == MouldShape.ring);
      final r = _rectOf(ring);
      await _drag(
        tester,
        Offset(r.center.dx, r.top + 8),
        const Offset(6, 1),
        'dial',
        surface: () => ring,
        kind: PointerDeviceKind.mouse,
      );
    });

    testWidgets('a slider', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: PolariscopeSlider(
              value: 0.2,
              semanticLabel: 'Volume',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final track = _surfaces(tester)
          .where((s) => s.stress != null)
          .reduce((a, b) => a.size.width > b.size.width ? a : b);
      final r = _rectOf(track);
      await _drag(
        tester,
        Offset(r.left + r.width * 0.6, r.center.dy),
        const Offset(10, 0),
        'slider',
        surface: () => track,
      );
    });

    testWidgets('a row lifted off a list', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            height: 300,
            child: PolariscopeReorderableList<String>(
              items: const ['Draft', 'Review', 'Send'],
              labelOf: (s) => s,
              onReorder: (_, _) {},
            ),
          ),
        ),
      );
      final row = tester.getRect(find.text('Draft'));
      final handle = tester
          .renderObjectList<RenderBox>(
            find.ancestor(
              of: find.byWidgetPredicate(
                (w) =>
                    w is PolariscopeIcon &&
                    w.icon == PolariscopeIcons.dragHandle,
              ),
              matching: find.byType(Moulding),
            ),
          )
          .map(_rectOf)
          .firstWhere((r) => (r.center.dy - row.center.dy).abs() < 20);
      RenderPolariscopeSurface lifted() => tester.renderObject(
        find
            .descendant(
              of: find.byWidgetPredicate(
                (w) => w is Moulding && w.followsPointer,
              ),
              matching: find.byType(PolariscopeSurface),
            )
            .first,
      );
      await _drag(
        tester,
        handle.center,
        const Offset(0, 12),
        'lifted row',
        surface: lifted,
        n: 8,
        skip: 3,
      );
    });

    testWidgets('a carousel swipe', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 360,
            height: 300,
            child: PolariscopeCarousel(
              itemCount: 3,
              itemBuilder: (context, i) => Text('Slide $i'),
            ),
          ),
        ),
      );
      final frame = _surfaces(tester)
          .where((s) => s.stress != null)
          .reduce((a, b) => a.size.width > b.size.width ? a : b);
      await _drag(
        tester,
        _rectOf(frame).center,
        const Offset(-14, 0),
        'carousel',
        surface: () => frame,
      );
    });

    testWidgets('a list scrolled under the finger', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            height: 300,
            child: ListView(
              children: [
                for (var i = 0; i < 20; i++)
                  PolariscopeListTile(title: Text('Row $i'), onTap: () {}),
              ],
            ),
          ),
        ),
      );
      final row = tester.getCenter(find.text('Row 2'));
      RenderPolariscopeSurface? held;
      await _drag(
        tester,
        row,
        const Offset(0, -10),
        'scrolled row',
        surface: () => held ??= _under(tester, row - const Offset(0, 20)),
      );
    });
  });
}
