import 'dart:typed_data';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

/// Checks that a row lights whole: its fill under a pointer runs under the
/// menu key or the grip on it, the row and its key are two stops, and a press
/// on the key leaves the row alone. What a look lights in a row's middle alone
/// (a check box, a lamp, a glint) is no fill, and isn't measured.
///
/// [menus] is false for an edition whose rows have no menu key: a swipe and a
/// long press hold a task's commands there.
void checkRows({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
  bool menus = true,
}) {
  Future<void> open(WidgetTester tester, String query, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(
      Uri.parse('https://stint.example/?$query'),
    );
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      app(launch.sharing(settings), StintRepository(clock: () => studyMorning)),
    );
    await tester.pumpAndSettle();
  }

  // What the window shows.
  Future<_Picture> shot(WidgetTester tester) async {
    final view = tester.binding.renderViews.first;
    final size = view.size;
    final data = await tester.runAsync(() async {
      // The layer the frame just painted, as a golden file's matcher takes it.
      // ignore: invalid_use_of_protected_member
      final layer = view.debugLayer! as OffsetLayer;
      final image = await layer.toImage(Offset.zero & size);
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!;
    });
    return _Picture(data!, size.width.toInt(), size.height.toInt());
  }

  // Every control a screen reader stops on, by what it says.
  List<({String label, Rect box})> stops(WidgetTester tester) {
    final all = <({String label, Rect box})>[];
    void visit(SemanticsNode node, Matrix4 up) {
      final at = node.transform == null ? up : up.multiplied(node.transform!);
      final data = node.getSemanticsData();
      if (!node.isMergedIntoParent && data.hasAction(SemanticsAction.tap)) {
        all.add((
          label: data.label.isEmpty ? data.tooltip : data.label,
          box: MatrixUtils.transformRect(at, node.rect),
        ));
      }
      node.visitChildren((child) {
        visit(child, at);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
      Matrix4.identity(),
    );
    return all;
  }

  for (final (width, height) in const [(402.0, 874.0), (1440.0, 900.0)]) {
    for (final lang in const ['en', 'ar']) {
      testWidgets('a task lights whole at $width in $lang', skip: !menus, (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await open(
          tester,
          'page=tasks&lang=$lang&reducedMotion=true',
          Size(width, height),
        );
        final all = stops(tester);
        final keys = all.where((s) => s.label.contains('ST-101'));
        expect(
          keys,
          hasLength(1),
          reason: "the first task's menu among ${all.map((s) => s.label)}",
        );
        final key = keys.single.box;
        final rows = all.where(
          (s) =>
              s.box.width > width / 5 &&
              s.box.height > 30 &&
              s.box.top <= key.center.dy &&
              s.box.bottom >= key.center.dy,
        );
        expect(rows, isNotEmpty, reason: 'a row under the menu key');
        final row = rows.first.box;
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: const Offset(1, 1));
        await tester.pumpAndSettle();
        final rest = await shot(tester);
        final band = Rect.fromLTRB(0, row.top, width, row.bottom);
        await mouse.moveTo(row.center);
        await tester.pumpAndSettle();
        final lit = await shot(tester);
        final fill = rest.changed(lit, band);
        if (fill != null && fill.width > row.width * .75) {
          // A fill may stand a little inside its row.
          expect(fill.left, lessThan(key.left + 5), reason: 'the fill');
          expect(fill.right, greaterThan(key.right - 5), reason: 'the fill');
        }
        // On the key, the row stays as it was, and stays so as the key goes
        // down: seen at the row's far end, clear of the key's tooltip.
        final far = key.center.dx > row.center.dx
            ? Rect.fromLTRB(
                row.left,
                row.top + 2,
                row.left + 24,
                row.bottom - 2,
              )
            : Rect.fromLTRB(
                row.right - 24,
                row.top + 2,
                row.right,
                row.bottom - 2,
              );
        await mouse.moveTo(Offset.lerp(row.center, key.center, .8)!);
        await tester.pumpAndSettle();
        // In some looks the row's light follows the pointer.
        final still = lit.changed(await shot(tester), far) == null;
        await mouse.moveTo(key.center);
        await tester.pumpAndSettle();
        final onKey = await shot(tester);
        if (still) {
          expect(
            lit.changed(onKey, far),
            isNull,
            reason: 'the row under a pointer on its key',
          );
        }
        await mouse.down(key.center);
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          onKey.changed(await shot(tester), far),
          isNull,
          reason: 'the row as its key goes down',
        );
        await mouse.moveTo(const Offset(1, 1));
        await mouse.up();
        await tester.pumpAndSettle();
        semantics.dispose();
      });

      testWidgets("a row of today's plan lights whole at $width in $lang", (
        tester,
      ) async {
        await open(
          tester,
          'page=today&lang=$lang&reducedMotion=true',
          Size(width, 2400),
        );
        final lists = find.byWidgetPredicate((w) => w is RawReorderableList);
        if (lists.evaluate().isEmpty) {
          return markTestSkipped("the plan is Flutter's own reorderable list");
        }
        final list = tester.getRect(lists.first);
        final second = find.descendant(
          of: lists.first,
          matching: find.byKey(const ValueKey('plan-ST-102')),
        );
        final row = tester.getRect(second);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: const Offset(1, 1));
        await tester.pumpAndSettle();
        final rest = await shot(tester);
        await mouse.moveTo(Offset(list.center.dx, row.center.dy));
        await tester.pumpAndSettle();
        final band = Rect.fromLTRB(0, row.top, width, row.bottom);
        final fill = rest.changed(await shot(tester), band);
        if (fill != null && fill.width > list.width * .75) {
          expect(fill.left, lessThanOrEqualTo(list.left + 8));
          expect(fill.right, greaterThanOrEqualTo(list.right - 8));
        }
        await mouse.removePointer();
        await tester.pumpAndSettle();
      });
    }
  }
}

/// A frame's pixels.
class _Picture {
  _Picture(this.data, this.width, this.height);
  final ByteData data;
  final int width, height;

  /// The bounds of what differs in [band] from [other], or null.
  Rect? changed(_Picture other, Rect band) {
    var left = width, top = height, right = -1, bottom = -1;
    for (
      var y = band.top.ceil().clamp(0, height);
      y < band.bottom.floor().clamp(0, height);
      y++
    ) {
      for (
        var x = band.left.ceil().clamp(0, width);
        x < band.right.floor().clamp(0, width);
        x++
      ) {
        final i = (y * width + x) * 4;
        var apart = 0;
        for (var k = 0; k < 3; k++) {
          apart += (data.getUint8(i + k) - other.data.getUint8(i + k)).abs();
        }
        if (apart > 3) {
          if (x < left) left = x;
          if (x > right) right = x;
          if (y < top) top = y;
          if (y > bottom) bottom = y;
        }
      }
    }
    return right < 0
        ? null
        : Rect.fromLTRB(
            left.toDouble(),
            top.toDouble(),
            right + 1.0,
            bottom + 1.0,
          );
  }
}
