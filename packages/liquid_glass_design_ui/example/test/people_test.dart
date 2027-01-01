import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/people.dart';

import 'support/bring.dart';

void main() {
  final page = find.byType(Scrollable).first;
  Future<List<bool>> open(WidgetTester t) async {
    t.view
      ..physicalSize = const Size(804, 1748)
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    final closed = <bool>[];
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => PeoplePage(
          brightness: Brightness.light,
          kind: GlassKind.regular,
          onClose: () => closed.add(true),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    return closed;
  }

  // Off Apple's systems, as in a test, the shortcuts are on Control.
  Future<void> chord(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(key);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('the shortcuts on the page work: next stop, send again, back', (
    t,
  ) async {
    final closed = await open(t);
    await t.scrollUntilVisible(find.text('Not sent'), 300, scrollable: page);
    expect(find.text('Not sent'), findsOneWidget);
    await chord(t, LogicalKeyboardKey.keyR);
    expect(find.text('Not sent'), findsNothing);
    expect(find.text('Start again'), findsNothing);
    for (var i = 0; i < 3; i++) {
      await chord(t, LogicalKeyboardKey.arrowRight);
    }
    expect(find.text('Start again'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, [true]);
  });

  testWidgets(
    'her face goes to the messages, and a held message can be deleted',
    (t) async {
      await open(t);
      final screen = t.view.physicalSize.height / t.view.devicePixelRatio;
      // Far down the page, it is not even built yet.
      expect(
        find.text('Bring water.').evaluate().isEmpty ||
            t.getRect(find.text('Bring water.')).top > screen,
        isTrue,
      );
      await t.tap(
        find.bySemanticsLabel('Mira Okafor, online: go to the messages'),
      );
      await t.pumpAndSettle();
      expect(t.getRect(find.text('Bring water.')).bottom, lessThan(screen));
      final gesture = await t.startGesture(
        t.getCenter(find.text('See you at the lookout.')),
      );
      await t.pump(const Duration(milliseconds: 800));
      await gesture.up();
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(find.text('See you at the lookout.'), findsNothing);
      expect(find.text('Bring water.'), findsOneWidget);
    },
  );

  testWidgets(
    'a trail card chooses the trail whose facts show; a tag goes with its cross and comes back',
    (t) async {
      await open(t);
      await t.scrollUntilVisible(
        find.text('Earth and boardwalk'),
        300,
        scrollable: page,
      );
      await bring(t, find.text('Coast walk'));
      await t.pump();
      await t.tap(find.text('Coast walk'));
      await t.pumpAndSettle();
      expect(find.text('Sand and rock'), findsOneWidget);
      expect(find.text('9.2 km · 3 h · chosen'), findsOneWidget);
      await bring(t, find.bySemanticsLabel('Remove Lakes'));
      await t.pump();
      await t.tap(find.bySemanticsLabel('Remove Lakes'));
      await t.pumpAndSettle();
      expect(find.text('Lakes'), findsNothing);
      await t.tap(find.text('Put them back'));
      await t.pumpAndSettle();
      expect(find.text('Lakes'), findsOneWidget);
    },
  );
}
