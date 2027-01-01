import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

RawRefreshIndicatorDetails? _state;
int _refreshes = 0;
Completer<void>? _pending;

final GlobalKey<RawRefreshIndicatorState> _key = GlobalKey();

// The bare reference painter: the mode's name in the indicator's room.
Widget _list({ScrollPhysics? physics}) => harness(_view(physics: physics));

Widget _view({ScrollPhysics? physics}) => RawRefreshIndicator(
  key: _key,
  onRefresh: () {
    _refreshes++;
    return (_pending = Completer<void>()).future;
  },
  indicatorBuilder: (context, state) {
    _state = state;
    return Center(child: Text(state.mode.name));
  },
  child: ListView.builder(
    physics: physics,
    itemCount: 30,
    itemExtent: 50,
    itemBuilder: (context, i) => Text('row $i'),
  ),
);

void main() {
  setUp(() {
    _state = null;
    _refreshes = 0;
    _pending = null;
  });

  behaviourContract(
    'RawRefreshIndicator',
    build: (c) => _view(),
    node: () => find.byType(RawRefreshIndicator),
    semantics: isSemantics(
      customActions: const [CustomSemanticsAction(label: 'Refresh')],
    ),
    noDisabledState: 'a list that may not refresh leaves it out',
    motion: (p) async {
      unawaited(_key.currentState!.refresh());
      await p.tester.pump();
      expect(_state!.mode, RawRefreshIndicatorMode.refresh);
      _pending!.complete();
      await p.tester.pump();
      await p.tester.pump(const Duration(milliseconds: 300));
    },
  );

  // Android's and the web's flag, then iOS's alone.
  for (final ios in [false, true]) {
    testWidgets('Reduce Motion${ios ? ', iOS\'s alone,' : ''} moves the '
        'indicator at once, in and out', (tester) async {
      if (ios) iosReduceMotion(tester);
      await tester.pumpWidget(harness(_view(), reduceMotion: !ios));
      final rest = tester
          .widget<RawRefreshIndicator>(find.byType(RawRefreshIndicator))
          .restExtent;
      unawaited(_key.currentState!.refresh());
      await tester.pump();
      expect(_state!.extent, rest, reason: 'in at once');
      expect(tester.hasRunningAnimations, isFalse);
      _pending!.complete();
      await tester.pump();
      await tester.pump();
      expect(_state!.mode, RawRefreshIndicatorMode.done);
      expect(_state!.extent, 0, reason: 'out at once');
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(milliseconds: 200));
    });
  }

  for (final (name, physics) in [
    ('clamping', const ClampingScrollPhysics()),
    ('bouncing', const BouncingScrollPhysics()),
  ]) {
    testWidgets('$name: a short pull springs back; a long one refreshes '
        'until it completes', (tester) async {
      await tester.pumpWidget(_list(physics: physics));
      final short = await tester.startGesture(const Offset(200, 200));
      await short.moveBy(const Offset(0, 20));
      await short.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(_state!.mode, RawRefreshIndicatorMode.drag);
      await short.up();
      await tester.pumpAndSettle();
      expect(_refreshes, 0);

      final long = await tester.startGesture(const Offset(200, 200));
      await long.moveBy(const Offset(0, 20));
      for (var i = 0; i < 6; i++) {
        await long.moveBy(const Offset(0, 40));
        await tester.pump();
      }
      expect(_state!.mode, RawRefreshIndicatorMode.armed);
      await long.up();
      await tester.pumpAndSettle();
      expect(_refreshes, 1);
      expect(_state!.mode, RawRefreshIndicatorMode.refresh);
      expect(find.text('refresh'), findsOneWidget);
      _pending!.complete();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('refresh'), findsNothing);
    });
  }

  // A bouncing list gives way by a share of its height, and by no more: in a
  // short one 80 pixels would never come.
  for (final (height, pulled) in [(120.0, 300.0), (120.0, 60.0)]) {
    testWidgets('a list ${height.round()} high, pulled by ${pulled.round()}', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Center(
            child: SizedBox(
              height: height,
              child: _view(physics: const BouncingScrollPhysics()),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(RawRefreshIndicator)),
      );
      for (var i = 0; i < 20; i++) {
        await gesture.moveBy(Offset(0, pulled / 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final far = pulled > 100;
      expect(_state!.progress, far ? greaterThan(1) : lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_refreshes, far ? 1 : 0);
      _pending?.complete();
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a screen reader and the app can refresh without a pull', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_list());
    final target = semanticsOf(tester, find.byType(RawRefreshIndicator));
    final owner = semanticsOwner();
    owner.performAction(
      target.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Refresh'),
      ),
    );
    await tester.pump();
    expect(_refreshes, 1);
    _pending!.complete();
    await tester.pumpAndSettle();
    expect(tester.takeAnnouncements().map((a) => a.message), [
      'Refreshing',
      'Refreshed',
    ], reason: 'a screen reader is told it started and finished');
    unawaited(_key.currentState!.refresh());
    await tester.pump();
    expect(_refreshes, 2);
    _pending!.complete();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    semantics.dispose();
  });
}
