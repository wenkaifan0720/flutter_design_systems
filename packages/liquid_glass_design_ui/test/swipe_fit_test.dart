import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The room a swiped row's actions take, on rows of 44 to 90 points on a phone: the name is under the icon where there is room for it, beside it
// on a lower row, and left out where three would leave nothing of the row. Everything is within a tenth of a point: the spring that opens the
// row ends a little short of its rest.
void main() {
  Future<void> open(
    WidgetTester t,
    List<String> names, {
    double high = 44,
    double text = 1,
    RawSwipeActionsController? controller,
    bool start = false,
  }) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final actions = [
      for (final name in names)
        GlassSwipeAction(
          label: name,
          icon: SizedBox.square(key: ValueKey(name), dimension: 12),
          onPressed: () {},
        ),
    ];
    await t.pumpWidget(
      GlassApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 370,
            height: high,
            child: GlassSwipeRow(
              controller: controller,
              startActions: start ? actions : const [],
              endActions: start ? const [] : actions,
              child: const SizedBox.expand(key: Key('row')),
            ),
          ),
        ),
      ),
    );
    if (controller == null) {
      await t.timedDrag(
        find.byKey(const Key('row')),
        const Offset(-120, 0),
        const Duration(milliseconds: 400),
      );
    } else {
      start ? controller.openStartActions() : controller.openEndActions();
    }
    await t.pumpAndSettle();
  }

  Rect capsule(WidgetTester t, String name) => t.getRect(
    find
        .ancestor(
          of: find.byKey(ValueKey(name)),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  double words(WidgetTester t, String name) => t.getSize(find.text(name)).width;
  Rect row(WidgetTester t) => t.getRect(find.byKey(const Key('row')));

  for (final (high, tall, wide, top) in [
    (60.0, 32.33, 60.0, 4.0),
    (76.0, 48.33, 60.0, 4.0),
    (77.0, 49.33, 60.0, 4.0),
    (78.0, 50.0, 50.0, 4.17),
    (90.0, 50.0, 50.0, 10.17),
  ]) {
    testWidgets('on a row ${high.round()} high the name is under its icon', (
      t,
    ) async {
      await open(t, ['Go', 'Ok'], high: high);
      for (final name in ['Go', 'Ok']) {
        final it = capsule(t, name), label = t.getRect(find.text(name));
        expect(it.height, closeTo(tall, .1));
        expect(it.width, closeTo(wide, .1));
        // The test font's line is a third of a point higher than Apple's.
        expect(it.top, closeTo(top, .2));
        expect(label.top - it.bottom, closeTo(4, .1));
        expect(label.center.dx, closeTo(it.center.dx, .1));
      }
      expect(
        capsule(t, 'Go').right - capsule(t, 'Ok').right,
        closeTo(wide + 10, .1),
      );
      // What is left of the row ends 10 before them.
      expect(row(t).right, closeTo(capsule(t, 'Ok').left - 10, .1));
    });
  }

  for (final (high, tall, top) in [
    (44.0, 36.0, 4.0),
    (52.0, 44.0, 4.0),
    (58.0, 50.0, 4.0),
    (59.0, 50.0, 4.5),
  ]) {
    testWidgets('on a row ${high.round()} high the name is beside its icon', (
      t,
    ) async {
      await open(t, ['Go', 'Ask'], high: high);
      final go = capsule(t, 'Go'), ask = capsule(t, 'Ask');
      expect(ask.height, closeTo(tall, .1));
      expect(ask.top, closeTo(top, .1));
      // As wide as the widest name needs, both of them.
      expect(ask.width, closeTo(words(t, 'Ask') + 47.5, .1));
      expect(go.width, closeTo(ask.width, .1));
      expect(go.left - ask.right, closeTo(10, .1));
      expect(row(t).right, closeTo(ask.left - 10, .1));
      final label = t.getRect(find.text('Ask'));
      expect(label.center.dy, closeTo(ask.center.dy, .1));
      expect(
        t.widget<Text>(find.text('Ask')).style!.color,
        const Color(0xFFFFFFFF),
      );
    });
  }

  testWidgets('a long name there takes its own room and no more', (t) async {
    await open(t, ['Go', 'Archive']);
    for (final name in ['Go', 'Archive']) {
      expect(capsule(t, name).width, closeTo(words(t, name) + 42.5, .1));
    }
    expect(row(t).right, closeTo(capsule(t, 'Archive').left - 10, .1));
  });

  testWidgets('names that would take the whole row are left out', (t) async {
    const names = ['Archive', 'Forward', 'Unread it'];
    await open(t, names);
    for (final name in names) {
      expect(find.text(name), findsNothing);
      expect(capsule(t, name).width, closeTo(60, .1));
      expect(capsule(t, name).height, closeTo(36, .1));
    }
  });

  testWidgets('a long name under its icon widens all of them', (t) async {
    await open(t, ['Go', 'Forward'], high: 76);
    expect(capsule(t, 'Forward').width, closeTo(words(t, 'Forward'), .1));
    expect(capsule(t, 'Go').width, closeTo(words(t, 'Forward'), .1));
  });

  testWidgets('a name grows with the text up to 17 points', (t) async {
    await open(t, ['Go'], high: 76, text: 53 / 17);
    expect(t.getSize(find.text('Go')).height, closeTo(20.37, .5));
    expect(capsule(t, 'Go').height, closeTo(43.63, .1));
  });

  for (final start in [false, true]) {
    testWidgets(
      "a controller opens the ${start ? 'start' : 'end'} as far as they need",
      (t) async {
        final controller = RawSwipeActionsController();
        await open(t, ['Go', 'Archive'], controller: controller, start: start);
        final last = capsule(t, 'Archive');
        expect(
          start ? row(t).left - last.right : last.left - row(t).right,
          closeTo(10, .1),
        );
        expect(last.width, closeTo(words(t, 'Archive') + 42.5, .1));
      },
    );
  }
}
