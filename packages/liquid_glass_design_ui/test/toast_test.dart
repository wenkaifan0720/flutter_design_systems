import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  late int undone;
  setUp(() => undone = 0);

  // A page with an archive button near the top; its toast says Archived, with Undo.
  Widget page({bool calm = false}) => SizedBox.expand(
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: calm),
        child: GlassToaster(
          child: Builder(
            builder: (context) => Align(
              alignment: const Alignment(0, -.5),
              child: GlassToastAnchor(
                tag: 'archive',
                child: GlassButton(
                  onPressed: () => GlassToaster.show(
                    context,
                    RawToast(
                      message: 'Archived',
                      actionLabel: 'Undo',
                      onAction: () => undone++,
                    ),
                    from: 'archive',
                  ),
                  child: const Text('Archive'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> wait(WidgetTester t, int ms) async {
    for (var i = 0; i < ms ~/ 16; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  bool shown(WidgetTester t, String words) =>
      find.text(words).hitTestable().evaluate().isNotEmpty;

  testWidgets('it stands over the keyboard, and the page under it stays', (
    t,
  ) async {
    late EdgeInsets inside;
    Future<void> show(double keyboard) => t.pumpWidget(
      stage(
        MediaQuery(
          data: MediaQueryData(
            size: t.view.physicalSize / t.view.devicePixelRatio,
            padding: EdgeInsets.only(bottom: math.max(34 - keyboard, 0)),
            viewPadding: const EdgeInsets.only(bottom: 34),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: GlassToaster(
            child: Builder(
              builder: (context) {
                inside = MediaQuery.paddingOf(context);
                return const SizedBox.expand(key: Key('page'));
              },
            ),
          ),
        ),
      ),
    );
    await show(0);
    final page = t.getRect(find.byKey(const Key('page')));
    GlassToaster.show(
      t.element(find.byKey(const Key('page'))),
      const RawToast(message: 'Saved', duration: Duration(minutes: 1)),
    );
    await wait(t, 600);
    final low = t.getRect(find.byType(Glass).last);
    expect(low.bottom, closeTo(page.bottom - 34 - 24, .5));
    await show(200);
    await wait(t, 600);
    expect(
      t.getRect(find.byType(Glass).last).bottom,
      closeTo(page.bottom - 200 - 24, .5),
    );
    expect(t.getRect(find.byKey(const Key('page'))), page);
    expect(inside.bottom, 0);
    await show(0);
    await wait(t, 600);
    expect(t.getRect(find.byType(Glass).last), low);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'its glass comes out of the button, rests at the bottom, and goes back into the button on Undo',
    (t) async {
      await t.pumpWidget(stage(page()));
      final home = t.getCenter(find.text('Archive'));
      await t.tap(find.text('Archive'));
      await wait(t, 100);
      // On its way the button lies over the page, joined to the toast's glass; the toast's own place waits.
      expect(find.text('Archive'), findsOneWidget);
      expect(shown(t, 'Undo'), isFalse);
      // It has come to rest after about .6 s.
      await wait(t, 600);
      expect(
        t.getCenter(find.text('Archive')),
        home,
        reason: 'the button is back in its place',
      );
      expect(shown(t, 'Undo'), isTrue);
      expect(
        t.getCenter(find.text('Archived').last).dy,
        greaterThan(400),
        reason: 'at the bottom',
      );
      await t.tap(find.text('Undo').last);
      expect(undone, 1);
      await wait(t, 100);
      expect(shown(t, 'Undo'), isFalse, reason: 'its glass is on its way back');
      await wait(t, 1200);
      expect(find.text('Archived'), findsNothing);
      expect(t.getCenter(find.text('Archive')), home);
    },
  );

  testWidgets('without its action it fades where it is, after its time', (
    t,
  ) async {
    await t.pumpWidget(stage(page()));
    final home = t.getCenter(find.text('Archive'));
    await t.tap(find.text('Archive'));
    await wait(t, 1200);
    await t.pump(const Duration(seconds: 4));
    await wait(t, 800);
    expect(find.text('Archived'), findsNothing);
    expect(t.getCenter(find.text('Archive')), home);
    expect(undone, 0);
  });

  testWidgets('a toast for a button that is gone, or none, fades in and out', (
    t,
  ) async {
    await t.pumpWidget(
      stage(
        SizedBox.expand(
          child: GlassToaster(
            child: Builder(
              builder: (context) => Center(
                child: GlassButton(
                  onPressed: () => GlassToaster.show(
                    context,
                    const RawToast(message: 'Saved'),
                    from: 'nothing',
                  ),
                  child: const Text('Save'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Save'));
    await wait(t, 600);
    expect(shown(t, 'Saved'), isTrue);
  });

  testWidgets(
    'with Reduce Motion nothing flows: the button stays and the toast fades',
    (t) async {
      await t.pumpWidget(stage(page(calm: true)));
      final home = t.getCenter(find.text('Archive'));
      await t.tap(find.text('Archive'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      expect(t.getCenter(find.text('Archive')), home);
      expect(
        find.text('Archived'),
        findsOneWidget,
        reason: 'no copy on a stage',
      );
      await wait(t, 800);
      await t.tap(find.text('Undo'));
      await wait(t, 800);
      expect(undone, 1);
      expect(find.text('Archived'), findsNothing);
    },
  );

  testWidgets(
    'the keyboard reaches it after the page and its action is a stop that Enter runs; a screen reader hears it',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(page()));
      await t.tap(find.text('Archive'));
      await wait(t, 1200);
      expect(find.bySemanticsLabel('Archived'), findsOneWidget);
      expect(
        t
            .getSemantics(find.text('Undo').last)
            .getSemanticsData()
            .flagsCollection
            .isButton,
        isTrue,
      );
      // The button, the toast, its action.
      for (var i = 0; i < 3; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
      }
      // The action has the focus: the toast itself shows no ring round it.
      expect(
        t
            .widget<Ring>(
              find
                  .ancestor(
                    of: find.byType(Glass).last,
                    matching: find.byType(Ring),
                  )
                  .first,
            )
            .shown,
        isFalse,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await wait(t, 1200);
      expect(undone, 1);
      expect(find.text('Archived'), findsNothing);
      heard.dispose();
    },
  );

  testWidgets('Escape sends it away where it is, without its action', (
    t,
  ) async {
    await t.pumpWidget(stage(page()));
    final home = t.getCenter(find.text('Archive'));
    await t.tap(find.text('Archive'));
    await wait(t, 1200);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(t, 100);
    expect(
      t.getCenter(find.text('Archive')),
      home,
      reason: 'nothing flies back',
    );
    await wait(t, 800);
    expect(find.text('Archived'), findsNothing);
    expect(undone, 0);
  });

  testWidgets('right to left its action comes first', (t) async {
    await t.pumpWidget(stage(page(), way: TextDirection.rtl));
    await t.tap(find.text('Archive'));
    await wait(t, 1200);
    expect(
      t.getCenter(find.text('Undo').last).dx,
      lessThan(t.getCenter(find.text('Archived').last).dx),
    );
  });
}
