// Sheets on a screen that folds. Held as a book, each stands in one half. On a
// table a sheet lies over the fold, as it scrolls, unless a hinge hides a strip
// of it.
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _panel = Key('panel');

// Held as a book, with the status bar on its right side.
const _book = Size(951, 669);
const _bookHinge = Rect.fromLTWH(455.5, 0, 40, 669);
// Half open on a table, with the status bar at the top.
const _table = Size(669, 951);
const _tableHinge = Rect.fromLTWH(0, 455.5, 669, 40);

// Opens [route] on a screen of [size] with [hinge], and returns the insets that
// its panel has to keep clear of.
Future<EdgeInsets> _open(
  WidgetTester tester,
  Route<void> Function(Widget panel) route, {
  required Size size,
  required Rect hinge,
  required EdgeInsets padding,
  DisplayFeatureType type = DisplayFeatureType.fold,
  ValueListenable<DisplayFeatureState> state = const AlwaysStoppedAnimation(
    DisplayFeatureState.postureHalfOpened,
  ),
  double keyboard = 0,
  TextDirection direction = TextDirection.ltr,
  Size panel = const Size(double.infinity, 200),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  final navigator = GlobalKey<NavigatorState>();
  late EdgeInsets insets;
  await tester.pumpWidget(
    ValueListenableBuilder(
      valueListenable: state,
      builder: (context, state, child) => MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: padding,
          viewPadding: padding,
          viewInsets: EdgeInsets.only(bottom: keyboard),
          displayFeatures: [
            DisplayFeature(bounds: hinge, type: type, state: state),
          ],
        ),
        child: child!,
      ),
      child: Directionality(
        textDirection: direction,
        child: Navigator(
          key: navigator,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
  navigator.currentState!.push(
    route(
      Builder(
        builder: (context) {
          insets = MediaQuery.paddingOf(context);
          return SizedBox(
            key: _panel,
            width: panel.width,
            height: panel.height,
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return insets;
}

void main() {
  const bookBar = EdgeInsets.only(right: 80);
  const tableBar = EdgeInsets.only(top: 24);

  group('a bottom sheet', () {
    for (final safe in [false, true]) {
      testWidgets('fills one half of a book, useSafeArea: $safe', (
        tester,
      ) async {
        final insets = await _open(
          tester,
          (panel) =>
              RawBottomSheetRoute(useSafeArea: safe, builder: (_, _) => panel),
          size: _book,
          hinge: _bookHinge,
          padding: bookBar,
        );
        expect(
          tester.getRect(find.byKey(_panel)),
          const Rect.fromLTRB(0, 469, 455.5, 669),
        );
        expect(insets, EdgeInsets.zero, reason: 'the bar is on the other half');
      });

      testWidgets('lies over the fold on a table, useSafeArea: $safe', (
        tester,
      ) async {
        await _open(
          tester,
          (panel) =>
              RawBottomSheetRoute(useSafeArea: safe, builder: (_, _) => panel),
          size: _table,
          hinge: _tableHinge,
          padding: tableBar,
          panel: const Size(double.infinity, 800),
        );
        expect(
          tester.getRect(find.byKey(_panel)),
          const Rect.fromLTRB(0, 151, 669, 951),
        );
      });

      testWidgets('is under a hinge on a table, useSafeArea: $safe', (
        tester,
      ) async {
        final insets = await _open(
          tester,
          (panel) =>
              RawBottomSheetRoute(useSafeArea: safe, builder: (_, _) => panel),
          size: _table,
          hinge: _tableHinge,
          type: DisplayFeatureType.hinge,
          padding: tableBar,
          panel: const Size(double.infinity, 800),
        );
        expect(
          tester.getRect(find.byKey(_panel)),
          const Rect.fromLTRB(0, 495.5, 669, 951),
        );
        expect(insets, EdgeInsets.zero);
      });
    }

    testWidgets('is over a hinge while the keyboard is under it', (
      tester,
    ) async {
      await _open(
        tester,
        (panel) => RawBottomSheetRoute(builder: (_, _) => panel),
        size: _table,
        hinge: _tableHinge,
        type: DisplayFeatureType.hinge,
        padding: tableBar,
        keyboard: 320,
      );
      expect(
        tester.getRect(find.byKey(_panel)),
        const Rect.fromLTRB(0, 255.5, 669, 455.5),
      );
    });

    testWidgets('is in the right half from right to left, beside the bar', (
      tester,
    ) async {
      final insets = await _open(
        tester,
        (panel) => RawBottomSheetRoute(builder: (_, _) => panel),
        size: _book,
        hinge: _bookHinge,
        padding: bookBar,
        direction: TextDirection.rtl,
      );
      expect(
        tester.getRect(find.byKey(_panel)),
        const Rect.fromLTRB(495.5, 469, 951, 669),
      );
      expect(insets, bookBar);
    });

    testWidgets('is in the half nearest to its anchorPoint', (tester) async {
      final insets = await _open(
        tester,
        (panel) => RawBottomSheetRoute(
          anchorPoint: const Offset(double.maxFinite, 0),
          builder: (_, _) => panel,
        ),
        size: _book,
        hinge: _bookHinge,
        padding: bookBar,
      );
      expect(
        tester.getRect(find.byKey(_panel)),
        const Rect.fromLTRB(495.5, 469, 951, 669),
      );
      expect(insets, bookBar);
    });

    testWidgets('leaves the other half to the barrier for a screen reader', (
      tester,
    ) async {
      await _open(
        tester,
        (panel) => RawBottomSheetRoute(
          barrierLabel: 'Dismiss',
          builder: (_, _) => panel,
        ),
        size: _book,
        hinge: _bookHinge,
        padding: bookBar,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Dismiss')).rect,
        const Rect.fromLTRB(455.5, 0, 951, 669),
      );
    });

    testWidgets('moves into one half as the screen is folded', (tester) async {
      // As Android has it: a fold with no width.
      const fold = Rect.fromLTWH(475.5, 0, 0, 669);
      final state = ValueNotifier(DisplayFeatureState.postureFlat);
      addTearDown(state.dispose);
      await _open(
        tester,
        (panel) => RawBottomSheetRoute(builder: (_, _) => panel),
        size: _book,
        hinge: fold,
        state: state,
        padding: bookBar,
      );
      final panel = tester.element(find.byKey(_panel));
      expect(tester.getSize(find.byKey(_panel)).width, 951);
      state.value = DisplayFeatureState.postureHalfOpened;
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_panel)).width, 475.5);
      expect(tester.element(find.byKey(_panel)), same(panel));
    });

    testWidgets('stands on the keyboard over a fold on a table', (
      tester,
    ) async {
      await _open(
        tester,
        (panel) => RawBottomSheetRoute(builder: (_, _) => panel),
        size: _table,
        hinge: _tableHinge,
        padding: tableBar,
        keyboard: 320,
      );
      expect(
        tester.getRect(find.byKey(_panel)),
        const Rect.fromLTRB(0, 431, 669, 631),
      );
    });

    testWidgets('as a dialog is in the upper half on a table', (tester) async {
      await _open(
        tester,
        (panel) => RawBottomSheetRoute(
          dialogFrom: 600,
          builder: (_, _) =>
              Center(widthFactor: 1, heightFactor: 1, child: panel),
        ),
        size: _table,
        hinge: _tableHinge,
        padding: tableBar,
        panel: const Size(300, 200),
      );
      final panel = tester.getRect(find.byKey(_panel));
      // In the middle of what the bar and the dialog's margin leave.
      expect(panel.center.dx, closeTo(334.5, 1));
      expect(panel.center.dy, closeTo((24 + 455.5) / 2, 1));
    });

    testWidgets('is a dialog only in a half that is wide enough', (
      tester,
    ) async {
      late bool isDialog;
      await _open(
        tester,
        (panel) => RawBottomSheetRoute(
          dialogFrom: 600,
          builder: (_, sheet) {
            isDialog = sheet.isDialog;
            return panel;
          },
        ),
        size: _book,
        hinge: _bookHinge,
        padding: bookBar,
      );
      expect(isDialog, isFalse);
    });
  });

  group('a side sheet', () {
    testWidgets('leaves its gap in a half that is narrow', (tester) async {
      await _open(
        tester,
        (panel) => RawSideSheetRoute(builder: (_, _) => panel),
        size: const Size(720, 540),
        hinge: const Rect.fromLTWH(340, 0, 40, 540),
        padding: EdgeInsets.zero,
        panel: Size.infinite,
      );
      expect(
        tester.getRect(find.byKey(_panel)),
        const Rect.fromLTRB(436, 0, 720, 540),
      );
    });

    testWidgets('stands at its edge in a wide half, beside the bar', (
      tester,
    ) async {
      final insets = await _open(
        tester,
        (panel) => RawSideSheetRoute(builder: (_, _) => panel),
        size: _book,
        hinge: _bookHinge,
        padding: bookBar,
        panel: Size.infinite,
      );
      expect(
        tester.getRect(find.byKey(_panel)),
        const Rect.fromLTRB(591, 0, 951, 669),
      );
      expect(insets, bookBar);
    });

    for (final (type, bottom) in [
      (DisplayFeatureType.fold, 951.0),
      (DisplayFeatureType.hinge, 455.5),
    ]) {
      testWidgets('on a table goes down to $bottom beside a ${type.name}', (
        tester,
      ) async {
        final insets = await _open(
          tester,
          (panel) => RawSideSheetRoute(builder: (_, _) => panel),
          size: _table,
          hinge: _tableHinge,
          type: type,
          padding: tableBar,
          panel: Size.infinite,
        );
        expect(
          tester.getRect(find.byKey(_panel)),
          Rect.fromLTRB(309, 0, 669, bottom),
        );
        expect(insets, tableBar);
      });
    }
  });

  testWidgets('a dialog is in the middle of one half', (tester) async {
    await _open(
      tester,
      (panel) => RawModalDialogRoute(builder: (_, _) => Center(child: panel)),
      size: _book,
      hinge: _bookHinge,
      padding: bookBar,
      panel: const Size(300, 200),
    );
    expect(tester.getCenter(find.byKey(_panel)).dx, closeTo(455.5 / 2, .5));
  });
}
