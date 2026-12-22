import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A finger at the leading edge of a page that was pushed: what takes the page back, and what must not.
void main() {
  late GlobalKey<NavigatorState> navigator;

  Future<void> push(WidgetTester t, WidgetBuilder page) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    navigator = GlobalKey();
    await t.pumpWidget(
      GlassApp(
        navigatorKey: navigator,
        home: const GlassScope(child: Text('First')),
      ),
    );
    navigator.currentState!.push(
      GlassPageRoute<void>(
        builder: (context) => GlassScope(child: Builder(builder: page)),
      ),
    );
    await t.pump();
  }

  Future<void> swipe(WidgetTester t) async {
    await t.timedDragFrom(
      const Offset(5, 400),
      const Offset(300, 0),
      const Duration(milliseconds: 200),
    );
    await t.pumpAndSettle();
  }

  bool open() => find.text('Second').evaluate().isNotEmpty;

  testWidgets('a swipe takes the page back', (t) async {
    await push(t, (_) => const Text('Second'));
    await t.pumpAndSettle();
    await swipe(t);
    expect(open(), isFalse);
    expect(navigator.currentState!.userGestureInProgress, isFalse);
  });

  for (final ms in [16, 50, 120, 200, 260, 400]) {
    testWidgets('a tap at the edge $ms ms into a push leaves the page', (
      t,
    ) async {
      var taps = 0;
      await push(
        t,
        (_) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          child: const SizedBox.expand(child: Text('Second')),
        ),
      );
      await t.pump(Duration(milliseconds: ms));
      await t.tapAt(const Offset(10, 400));
      await t.pumpAndSettle();
      expect(open(), isTrue);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a scroll at the edge during a push leaves the page', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await push(
      t,
      (_) => ListView(
        controller: scroll,
        children: const [Text('Second'), SizedBox(height: 3000)],
      ),
    );
    await t.pump(const Duration(milliseconds: 250));
    await t.dragFrom(const Offset(10, 600), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(open(), isTrue);
    expect(navigator.currentState!.userGestureInProgress, isFalse);
    await t.dragFrom(const Offset(10, 600), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(100));
    navigator.currentState!.pop();
    await t.pumpAndSettle();
    expect(open(), isFalse);
  });

  testWidgets('a page caught on its way in stays where it shows', (t) async {
    await push(t, (_) => const Text('Second'));
    await t.pump(const Duration(milliseconds: 160));
    double at() => t.getTopLeft(find.text('Second')).dx;
    final before = at(), finger = await t.startGesture(const Offset(5, 400));
    expect(before, inExclusiveRange(20, 370));
    await finger.moveBy(const Offset(20, 0));
    await t.pump();
    expect(at(), moreOrLessEquals(before + 20, epsilon: 1));
    await finger.moveBy(const Offset(-20, 0));
    await finger.up();
    await t.pumpAndSettle();
    expect(navigator.currentState!.userGestureInProgress, isFalse);
  });

  testWidgets('pages replaced under a finger let go of it', (t) async {
    await push(t, (_) => const Text('Second'));
    await t.pumpAndSettle();
    final finger = await t.startGesture(const Offset(5, 400));
    await finger.moveBy(const Offset(60, 0));
    await t.pump();
    expect(navigator.currentState!.userGestureInProgress, isTrue);
    navigator.currentState!.pushAndRemoveUntil(
      GlassPageRoute<void>(
        builder: (_) => const GlassScope(child: Text('Third')),
      ),
      (_) => false,
    );
    await t.pumpAndSettle();
    await finger.up();
    await t.pumpAndSettle();
    expect(navigator.currentState!.userGestureInProgress, isFalse);
    expect(find.text('Third'), findsOneWidget);
  });

  testWidgets('a page with unsaved work stays, from the moment it has some', (
    t,
  ) async {
    var unsaved = false;
    late StateSetter set;
    final asked = <bool>[];
    await push(
      t,
      (_) => StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return PopScope(
            canPop: !unsaved,
            onPopInvokedWithResult: (popped, _) => asked.add(popped),
            child: const Text('Second'),
          );
        },
      ),
    );
    await t.pumpAndSettle();
    set(() => unsaved = true);
    await t.pump();
    await swipe(t);
    expect(open(), isTrue);
    set(() => unsaved = false);
    await t.pump();
    await swipe(t);
    expect(open(), isFalse);
    expect(asked, [true]);
  });

  testWidgets('a page with something of its own to close first stays', (
    t,
  ) async {
    late BuildContext page;
    await push(t, (context) {
      page = context;
      return const Text('Second');
    });
    await t.pumpAndSettle();
    final entry = LocalHistoryEntry();
    ModalRoute.of(page)!.addLocalHistoryEntry(entry);
    await t.pump();
    await swipe(t);
    expect(open(), isTrue);
    entry.remove();
    await t.pump();
    await swipe(t);
    expect(open(), isFalse);
  });
}
