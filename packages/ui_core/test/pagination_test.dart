// RawPageWindow: which pages a bar shows, the same places each look's own
// window gives. RawPagination: a key per page, the current one an enabled
// key marked selected that a press leaves be (the 12-03 B1 ruling), a step
// either way, gaps unread; the look paints and lays out every part.
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// Each look's own window, from its published source (public main
// 8a328da45), ported as it is: the model must give the same places.

// minimal_ui, pages from 0.
List<int?> _minimal(int page, int count, int siblings) {
  final shown = <int>{0, count - 1};
  for (var i = page - siblings; i <= page + siblings; i++) {
    if (i >= 0 && i < count) shown.add(i);
  }
  final sorted = shown.toList()..sort();
  final out = <int?>[];
  for (var i = 0; i < sorted.length; i++) {
    if (i > 0 && sorted[i] - sorted[i - 1] > 1) {
      if (sorted[i] - sorted[i - 1] == 2) {
        out.add(sorted[i] - 1);
      } else {
        out.add(null);
      }
    }
    out.add(sorted[i]);
  }
  return out;
}

// sketch_ui and material_expressive_ui (the same), pages from 1.
List<int?> _sketch(int page, int count, int siblings) {
  final shown = <int>{1, count};
  for (var p = page - siblings; p <= page + siblings; p++) {
    if (p >= 1 && p <= count) shown.add(p);
  }
  final sorted = shown.toList()..sort();
  final out = <int?>[];
  for (final (i, p) in sorted.indexed) {
    if (i > 0) {
      final gap = p - sorted[i - 1];
      if (gap == 2) {
        out.add(p - 1);
      } else if (gap > 2) {
        out.add(null);
      }
    }
    out.add(p);
  }
  return out;
}

// civic_ui, pages from 0.
List<int?> _civic(int count, int selected, int around) {
  final shown = <int>{
    0,
    count - 1,
    for (var i = selected - around; i <= selected + around; i++)
      if (i >= 0 && i < count) i,
  }.toList()..sort();
  final out = <int?>[];
  for (final (n, page) in shown.indexed) {
    if (n > 0) {
      final gap = page - shown[n - 1];
      if (gap == 2) out.add(page - 1);
      if (gap > 2) out.add(null);
    }
    out.add(page);
  }
  return out;
}

// terminal_ui and fluent2_design_ui (the same), pages from 1.
List<int?> _terminal(int page, int pageCount) {
  final out = <int?>[];
  int? last;
  for (var p = 1; p <= pageCount; p++) {
    final keep = p == 1 || p == pageCount || (p - page).abs() <= 1;
    if (!keep) continue;
    if (last != null && p - last > 1) out.add(null);
    out.add(p);
    last = p;
  }
  return out;
}

// clay_ui and lacquer_ui (the same), pages from 1.
List<int?> _clay(int page, int count, int siblings) {
  final places = 2 * siblings + 5;
  if (count <= places) return [for (var i = 1; i <= count; i++) i];
  final run = places - 2;
  final from = math.max(page - siblings, 1);
  final to = math.min(page + siblings, count);
  if (from <= 3) {
    return [for (var i = 1; i <= run; i++) i, null, count];
  }
  if (to >= count - 2) {
    return [1, null, for (var i = count - run + 1; i <= count; i++) i];
  }
  return [1, null, for (var i = from; i <= to; i++) i, null, count];
}

// gloss_ui, pages from 0.
List<int?> _gloss(int page, int count, int around) {
  if (count <= 2 * around + 5) return [for (var i = 0; i < count; i++) i];
  final shown = <int>{
    0,
    count - 1,
    for (var i = page - around; i <= page + around; i++)
      if (i >= 0 && i < count) i,
  };
  if (page <= around + 2) {
    for (var i = 0; i <= around * 2 + 2 && i < count; i++) {
      shown.add(i);
    }
  }
  if (page >= count - around - 3) {
    for (var i = count - 1; i >= count - around * 2 - 3 && i >= 0; i--) {
      shown.add(i);
    }
  }
  final sorted = shown.toList()..sort();
  final out = <int?>[];
  for (final (i, p) in sorted.indexed) {
    if (i > 0) {
      final gap = p - sorted[i - 1];
      if (gap == 2) {
        out.add(p - 1);
      } else if (gap > 2) {
        out.add(null);
      }
    }
    out.add(p);
  }
  return out;
}

// neumorphism_ui, pages from 0.
List<int?> _neumorphism(int current, int count, int slots) {
  final n = slots.isOdd ? slots : slots - 1;
  if (count <= n) return [for (var i = 0; i < count; i++) i];
  final side = (n - 5) ~/ 2;
  if (current <= n - 4) {
    return [for (var i = 0; i < n - 2; i++) i, null, count - 1];
  }
  if (current >= count - (n - 3)) {
    return [0, null, for (var i = count - (n - 2); i < count; i++) i];
  }
  return [
    0,
    null,
    for (var i = current - side; i <= current + side; i++) i,
    null,
    count - 1,
  ];
}

// keycap_ui, pages from 1.
List<int?> _keycap(int page, int pageCount) {
  if (pageCount <= 7) return [for (var i = 1; i <= pageCount; i++) i];
  final out = <int?>[1];
  final from = (page - 1).clamp(2, pageCount - 4);
  final to = (page + 1).clamp(5, pageCount - 1);
  if (from > 2) out.add(null);
  for (var i = from; i <= to; i++) {
    out.add(i);
  }
  if (to < pageCount - 1) out.add(null);
  out.add(pageCount);
  return out;
}

// ledger_ui, pages from 1.
List<int?> _ledger(int page, int pageCount) {
  if (pageCount <= 7) return [for (var i = 1; i <= pageCount; i++) i];
  final set = <int>{1, pageCount, page - 1, page, page + 1};
  if (page <= 3) set.addAll([2, 3, 4]);
  if (page >= pageCount - 2) {
    set.addAll([pageCount - 3, pageCount - 2, pageCount - 1]);
  }
  final pages = set.where((p) => p >= 1 && p <= pageCount).toList()..sort();
  final out = <int?>[];
  for (final (i, p) in pages.indexed) {
    if (i > 0 && p - pages[i - 1] > 1) out.add(null);
    out.add(p);
  }
  return out;
}

// appliance_ui, pages from 1.
List<int?> _appliance(int page, int pageCount) {
  if (pageCount <= 7) return [for (var p = 1; p <= pageCount; p++) p];
  final from = (page - 1).clamp(2, pageCount - 3);
  final to = (page + 1).clamp(4, pageCount - 1);
  return [
    1,
    if (from > 2) null,
    for (var p = from; p <= to; p++) p,
    if (to < pageCount - 1) null,
    pageCount,
  ];
}

// retro_desktop_ui at its default seven, pages from 0.
List<int?> _retro(int count, int page) {
  const most = 7;
  if (count <= most) return [for (var i = 0; i < count; i++) i];
  final keep = <int>{
    0,
    count - 1,
    page,
    if (page > 0) page - 1,
    if (page < count - 1) page + 1,
    if (page <= 2) ...[1, 2, 3],
    if (page >= count - 3) ...[count - 4, count - 3, count - 2],
  }.toList();
  keep.sort();
  final out = <int?>[];
  for (final i in keep) {
    if (out.isNotEmpty && out.last != null && i - out.last! > 1) {
      out.add(null);
    }
    out.add(i);
  }
  return out;
}

// The model's places as a look lists them: pages from [base], null a gap.
List<int?> _list(List<RawPageItem> items, int base) => [
  for (final item in items) item.isGap ? null : item.first + base,
];

// The model against [oracle] (pages from [base]) at every page of every
// count up to 40.
void _same(
  RawPageWindow window,
  List<int?> Function(int page, int count) oracle, {
  required int base,
}) {
  for (var count = 1; count <= 40; count++) {
    for (var page = 0; page < count; page++) {
      expect(
        _list(window.itemsFor(page, count), base),
        oracle(page + base, count),
        reason: 'page ${page + base} of $count',
      );
    }
  }
}

int? _changed;
final List<RawPageItemDetails> _items = [];
final List<RawPageStepDetails> _steps = [];

Widget _bar({
  int page = 2,
  int count = 12,
  bool on = true,
  bool steps = true,
  RawPageWindow window = const RawPageWindow(),
  String? label,
  RawPageLabel? pageLabel,
  RawPaginationLayoutBuilder? layout,
  MouseCursor? cursor,
  TextDirection dir = TextDirection.ltr,
}) => harness(
  Center(
    child: RawPagination(
      page: page,
      count: count,
      onChanged: on ? (p) => _changed = p : null,
      window: window,
      semanticLabel: label,
      semanticPageLabel: pageLabel,
      layoutBuilder: layout,
      mouseCursor: cursor,
      itemBuilder: (context, details) {
        _items.add(details);
        final item = details.item;
        return SizedBox(
          key: ValueKey(item.isGap ? 'g${item.first}' : 'k${item.first}'),
          width: 32,
          height: 32,
          child: Center(child: Text(item.isGap ? '…' : '${item.first + 1}')),
        );
      },
      stepBuilder: steps
          ? (context, details) {
              _steps.add(details);
              return SizedBox(
                key: ValueKey('s${details.step.name}'),
                width: 32,
                height: 32,
              );
            }
          : null,
    ),
  ),
  textDirection: dir,
);

// The key for [page], as the look's builder painted it.
Finder _key(int page) => find.byKey(ValueKey('k$page'));

RawPageItemDetails _last(int page) =>
    _items.lastWhere((d) => !d.item.isGap && d.item.first == page);

RawPageStepDetails _step(RawPageStep step) =>
    _steps.lastWhere((d) => d.step == step);

void main() {
  setUp(() {
    _changed = null;
    _items.clear();
    _steps.clear();
  });

  group('RawPageWindow', () {
    test(
      'compact, filling single gaps: minimal, sketch, expressive, civic',
      () {
        for (var s = 0; s <= 3; s++) {
          final window = RawPageWindow(
            siblings: s,
            shape: RawPageWindowShape.compact,
          );
          _same(window, (p, n) => _minimal(p, n, s), base: 0);
          _same(window, (p, n) => _sketch(p, n, s), base: 1);
          _same(window, (p, n) => _civic(n, p, s), base: 0);
        }
      },
    );

    test('compact, folding single gaps: terminal, fluent2', () {
      _same(
        const RawPageWindow(
          shape: RawPageWindowShape.compact,
          fillSingleGaps: false,
        ),
        _terminal,
        base: 1,
      );
    });

    test('stable, filling single gaps: clay, lacquer, gloss, neumorphism', () {
      for (var s = 0; s <= 3; s++) {
        final window = RawPageWindow(siblings: s);
        _same(window, (p, n) => _clay(p, n, s), base: 1);
        _same(window, (p, n) => _gloss(p, n, s), base: 0);
      }
      _same(const RawPageWindow(), (p, n) => _neumorphism(p, n, 7), base: 0);
    });

    test('stable, folding single gaps: keycap', () {
      _same(const RawPageWindow(fillSingleGaps: false), _keycap, base: 1);
    });

    test('end runs, folding single gaps: ledger, appliance, retro desktop', () {
      const window = RawPageWindow(
        shape: RawPageWindowShape.endRuns,
        fillSingleGaps: false,
      );
      _same(window, _ledger, base: 1);
      _same(window, _appliance, base: 1);
      _same(window, (p, n) => _retro(n, p), base: 0);
    });

    test('a gap names the pages it hides', () {
      final items = const RawPageWindow(shape: RawPageWindowShape.compact)
          .itemsFor(4, 12);
      expect(items, const [
        RawPageItem.page(0),
        RawPageItem.gap(1, 2),
        RawPageItem.page(3),
        RawPageItem.page(4),
        RawPageItem.page(5),
        RawPageItem.gap(6, 10),
        RawPageItem.page(11),
      ]);
      expect(items[1].hidden, 2);
      expect(items[1].page, isNull);
      expect(items[3].page, 4);
      expect(items[5].toString(), 'gap 6-10');
      expect(items[0].toString(), 'page 0');
    });

    test('a stable window keeps its places at every page', () {
      for (var s = 0; s <= 2; s++) {
        for (var b = 0; b <= 2; b++) {
          final window = RawPageWindow(siblings: s, boundaries: b);
          for (var page = 0; page < 30; page++) {
            expect(
              window.itemsFor(page, 30),
              hasLength(2 * b + 2 * s + 3),
              reason: 'siblings $s, boundaries $b, page $page',
            );
          }
        }
      }
    });

    test('no boundaries: the window alone, gaps to either end', () {
      expect(
        _list(
          const RawPageWindow(
            boundaries: 0,
            shape: RawPageWindowShape.compact,
            fillSingleGaps: false,
          ).itemsFor(5, 12),
          0,
        ),
        [null, 4, 5, 6, null],
      );
    });

    test('no pages, no places; a page past the end is held to it', () {
      expect(const RawPageWindow().itemsFor(0, 0), isEmpty);
      expect(const RawPageWindow().itemsFor(30, 3), const [
        RawPageItem.page(0),
        RawPageItem.page(1),
        RawPageItem.page(2),
      ]);
    });

    test('a look\'s own window', () {
      List<int?> own(int page, int count) => [page];
      final window = RawPageWindow.from(
        (page, count) => [RawPageItem.page(page)],
      );
      expect(window.itemsFor(3, 9), const [RawPageItem.page(3)]);
      expect(own(3, 9), [3]);
      expect(window.toString(), 'RawPageWindow.from(…)');
    });

    test('equal windows are equal', () {
      expect(
        const RawPageWindow(siblings: 2),
        RawPageWindow(siblings: math.max(2, 1)),
      );
      expect(
        const RawPageWindow().hashCode,
        RawPageWindow(siblings: math.min(1, 2)).hashCode,
      );
      expect(
        const RawPageWindow(),
        isNot(const RawPageWindow(fillSingleGaps: false)),
      );
    });
  });

  group('RawPagination', () {
    testWidgets('the current page: an enabled key, selected, a press a no-op', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_bar());
      final current = tester.widget<RawButton>(
        find.byWidgetPredicate(
          (w) => w is RawButton && w.semanticSelected == true,
        ),
      );
      expect(current.onPressed, isNotNull, reason: 'an enabled key (B1)');
      expect(
        tester.getSemantics(find.bySemanticsLabel('3 of 12')),
        isSemantics(
          label: '3 of 12',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(_last(2).current, isTrue);
      expect(_last(2).states, contains(WidgetState.selected));
      await tester.tap(_key(2));
      await tester.pump();
      expect(_changed, isNull, reason: 'it is where you are');
      semantics.dispose();
    });

    testWidgets('another page\'s key goes to its page', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_bar());
      expect(
        tester.getSemantics(find.bySemanticsLabel('4 of 12')),
        isSemantics(
          label: '4 of 12',
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(_key(3));
      expect(_changed, 3);
      semantics.dispose();
    });

    testWidgets('the steps go a page either way, off at the ends', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_bar(page: 0));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Previous page')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      expect(_step(RawPageStep.previous).enabled, isFalse);
      expect(_step(RawPageStep.previous).target, isNull);
      expect(_step(RawPageStep.next).target, 1);
      await tester.tap(find.byKey(const ValueKey('sprevious')));
      expect(_changed, isNull);
      await tester.tap(find.byKey(const ValueKey('snext')));
      expect(_changed, 1);
      await tester.pumpWidget(_bar(page: 11));
      expect(_step(RawPageStep.next).enabled, isFalse);
      await tester.tap(find.byKey(const ValueKey('sprevious')));
      expect(_changed, 10);
      semantics.dispose();
    });

    testWidgets('gaps, and all the builders paint, go unread', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_bar(page: 6));
      expect(find.text('…'), findsNWidgets(2));
      expect(find.bySemanticsLabel('…'), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^7$')), findsNothing);
      expect(find.bySemanticsLabel('7 of 12'), findsOneWidget);
      final gaps = _items.where((d) => d.item.isGap).toList();
      expect(gaps.map((d) => d.item), const [
        RawPageItem.gap(1, 4),
        RawPageItem.gap(8, 10),
      ]);
      semantics.dispose();
    });

    testWidgets('off, every key and step is off, the current one too', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_bar(on: false));
      expect(
        tester.getSemantics(find.bySemanticsLabel('3 of 12')),
        isSemantics(isSelected: true, hasEnabledState: true, isEnabled: false),
      );
      expect(_last(2).enabled, isFalse);
      expect(_last(3).enabled, isFalse);
      expect(_step(RawPageStep.next).enabled, isFalse);
      expect(
        _items.where((d) => d.item.isGap).every((d) => !d.enabled),
        isTrue,
      );
      await tester.tap(_key(3));
      expect(_changed, isNull);
      semantics.dispose();
    });

    testWidgets('the cursor clicks over every live key, the current one too', (
      tester,
    ) async {
      await tester.pumpWidget(_bar());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_key(2)));
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      await tester.pumpWidget(_bar(on: false));
      await mouse.moveTo(tester.getCenter(_key(3)));
      await mouse.moveTo(tester.getCenter(_key(2)));
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.basic,
      );
    });

    testWidgets('a given cursor shows over the keys', (tester) async {
      await tester.pumpWidget(_bar(cursor: SystemMouseCursors.help));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_key(3)));
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.help,
      );
    });

    testWidgets('Tab reaches each live step and key in order', (tester) async {
      await tester.pumpWidget(_bar(page: 0, count: 3));
      final reached = <String>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = FocusManager.instance.primaryFocus!.context!;
        reached.add(
          focused.findAncestorWidgetOfExactType<RawButton>()?.semanticLabel ??
              focused.widget.toString(),
        );
      }
      expect(reached, ['1 of 3', '2 of 3', '3 of 3', 'Next page']);
    });

    testWidgets('Enter on a key goes to its page; its focus stays on it', (
      tester,
    ) async {
      var page = 2;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => RawPagination(
              page: page,
              count: 12,
              onChanged: (p) => setState(() => page = p),
              itemBuilder: (context, details) => SizedBox(
                key: ValueKey('k${details.item.first}'),
                width: 32,
                height: 32,
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      // 1, 2, 3, 4: the fourth key.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(page, 3);
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        focused.findAncestorWidgetOfExactType<RawButton>()?.semanticLabel,
        '4 of 12',
      );
    });

    testWidgets('right to left, the previous step stands at the right', (
      tester,
    ) async {
      await tester.pumpWidget(_bar(dir: TextDirection.rtl));
      expect(
        tester.getCenter(find.byKey(const ValueKey('sprevious'))).dx,
        greaterThan(tester.getCenter(find.byKey(const ValueKey('snext'))).dx),
      );
      expect(
        tester.getCenter(_key(0)).dx,
        greaterThan(tester.getCenter(_key(11)).dx),
      );
    });

    testWidgets('a key\'s name: the position, or the look\'s own', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_bar(pageLabel: (p) => 'Page ${p + 1}'));
      expect(find.bySemanticsLabel('Page 3'), findsOneWidget);
      expect(find.bySemanticsLabel('3 of 12'), findsNothing);
      semantics.dispose();
    });

    testWidgets('named, the bar is a navigation region', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_bar(label: 'Results pages'));
      final data = tester
          .getSemantics(find.bySemanticsLabel('Results pages'))
          .getSemanticsData();
      expect(data.role, SemanticsRole.navigation);
      semantics.dispose();
    });

    testWidgets('the look lays the parts out', (tester) async {
      RawPaginationParts? parts;
      await tester.pumpWidget(
        _bar(
          layout: (context, p) {
            parts = p;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                p.previous!,
                Text('${p.page + 1} / ${p.count}'),
                p.next!,
              ],
            );
          },
        ),
      );
      expect(parts!.items, hasLength(7));
      expect(parts!.places, const RawPageWindow().itemsFor(2, 12));
      expect(parts!.places[5].isGap, isTrue);
      expect(parts!.page, 2);
      expect(find.text('3 / 12'), findsOneWidget);
      expect(_key(2), findsNothing, reason: 'it left the keys out');
      await tester.tap(find.byKey(const ValueKey('snext')));
      expect(_changed, 3);
    });

    testWidgets('without a step builder, no steps', (tester) async {
      await tester.pumpWidget(_bar(steps: false));
      expect(find.byKey(const ValueKey('snext')), findsNothing);
      expect(find.bySemanticsLabel('Next page'), findsNothing);
    });

    testWidgets('no pages: no keys, both steps off', (tester) async {
      await tester.pumpWidget(_bar(page: 0, count: 0));
      expect(_items, isEmpty);
      expect(_step(RawPageStep.previous).enabled, isFalse);
      expect(_step(RawPageStep.next).enabled, isFalse);
    });

    testWidgets('its window decides the keys', (tester) async {
      await tester.pumpWidget(
        _bar(
          page: 5,
          window: const RawPageWindow(
            shape: RawPageWindowShape.compact,
            fillSingleGaps: false,
          ),
        ),
      );
      for (final page in [0, 4, 5, 6, 11]) {
        expect(_key(page), findsOneWidget, reason: 'page $page');
      }
      for (final page in [1, 3, 7, 10]) {
        expect(_key(page), findsNothing, reason: 'page $page');
      }
      expect(find.byKey(const ValueKey('g1')), findsOneWidget);
      expect(find.byKey(const ValueKey('g7')), findsOneWidget);
      expect(
        tester.getCenter(find.byKey(const ValueKey('g1'))).dx,
        lessThan(tester.getCenter(_key(4)).dx),
      );
    });

    test('it describes itself', () {
      final props =
          RawPagination(
                page: 2,
                count: 12,
                onChanged: null,
                itemBuilder: (context, details) => const SizedBox(),
                window: const RawPageWindow(shape: RawPageWindowShape.compact),
              )
              .toDiagnosticsNode()
              .getProperties()
              .where((p) => !p.isFiltered(DiagnosticLevel.info))
              .map((p) => p.toString());
      expect(props, [
        'page: 2',
        'count: 12',
        'disabled',
        'has itemBuilder',
        'window: RawPageWindow(siblings: 1, boundaries: 1, shape: compact, '
            'fillSingleGaps: true)',
      ]);
    });
  });
}
