// A large title collapses into its bar as the page scrolls, as Cupertino's
// large title and Material's large app bar do: at rest it stands under the
// bar's row; scrolled, it slides under the row, the row's own title comes
// in, and the page's words keep pace with the finger.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

Widget _page(ScrollController controller) => MaterialApp(
  builder: (context, child) => GlossHost(child: child!),
  home: GlossScreen(
    scrollController: controller,
    topBar: const GlossTopBar(title: 'Books', large: true),
    body: Column(
      children: [
        for (var i = 0; i < 40; i++)
          SizedBox(height: 48, child: Text('Row $i')),
      ],
    ),
  ),
);

double _bar(WidgetTester tester) =>
    tester.getSize(find.byType(GlossBar).first).height;

// The row's title: the one in the bar's 56 px row.
Finder _rowTitle() => find.descendant(
  of: find.byType(GlossBar).first,
  matching: find.byWidgetPredicate(
    (w) => w is Text && w.data == 'Books' && w.maxLines == 1,
  ),
);

double _shown(WidgetTester tester) {
  final fades = find.ancestor(
    of: _rowTitle(),
    matching: find.byType(FadeTransition),
  );
  if (fades.evaluate().isEmpty) return _rowTitle().evaluate().isEmpty ? 0 : 1;
  return tester.widget<FadeTransition>(fades.first).opacity.value;
}

void main() {
  Future<ScrollController> pumpPhone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_page(controller));
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('scrolled past it, the large title has collapsed into the bar', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = await pumpPhone(tester);
    final rest = _bar(tester);
    expect(rest, greaterThan(GlossTopBar.height + 24), reason: 'large at rest');
    expect(_shown(tester), 0, reason: "the row's title waits at rest");
    expect(find.semantics.byLabel('Books'), findsOne);

    controller.jumpTo(300);
    await tester.pump();
    expect(_bar(tester), GlossTopBar.height, reason: 'the standard bar');
    expect(_shown(tester), 1, reason: "the row's title has come in");
    expect(
      find.semantics.byLabel('Books'),
      findsOne,
      reason: 'one heading, the bar\'s',
    );

    controller.jumpTo(0);
    await tester.pump();
    expect(_bar(tester), rest, reason: 'back at rest, large again');
    expect(_shown(tester), 0);
    handle.dispose();
  });

  testWidgets('mid-scroll the title slides under the row, the words keep '
      'pace', (tester) async {
    final controller = await pumpPhone(tester);
    final rest = _bar(tester);
    final large = rest - GlossTopBar.height;
    final first = tester.getTopLeft(find.text('Row 0')).dy;

    controller.jumpTo(large / 2);
    await tester.pump();
    expect(_bar(tester), moreOrLessEquals(rest - large / 2, epsilon: 0.01));
    expect(
      tester.getTopLeft(find.text('Row 0')).dy,
      moreOrLessEquals(first - large / 2, epsilon: 0.01),
    );
    // The large title's foot stays on the bar's foot; its head has gone
    // under the row.
    final headline = find.byWidgetPredicate(
      (w) => w is Text && w.data == 'Books' && w.maxLines == 2,
    );
    expect(
      tester.getTopLeft(headline).dy,
      lessThan(GlossTopBar.height),
      reason: 'under the row',
    );
    expect(_shown(tester), 0, reason: 'half way, the row waits');
  });

  testWidgets('a drag moves the words with the finger, one for one', (
    tester,
  ) async {
    await pumpPhone(tester);
    final first = tester.getTopLeft(find.text('Row 0')).dy;
    final gesture = await tester.startGesture(const Offset(195, 600));
    // Past the drag slop, then 30 px more.
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    final started = tester.getTopLeft(find.text('Row 0')).dy;
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Row 0')).dy,
      moreOrLessEquals(started - 30, epsilon: 0.01),
    );
    expect(started, lessThan(first));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('pulled past its start on iOS, the bar keeps to the top', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await pumpPhone(tester);
    final gesture = await tester.startGesture(const Offset(195, 300));
    await gesture.moveBy(const Offset(0, 160));
    await tester.pump();
    expect(tester.getTopLeft(find.byType(GlossBar).first).dy, 0);
    await gesture.up();
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('on a desk the title stays in the strip and nothing pins', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_page(controller));
    await tester.pumpAndSettle();
    expect(_bar(tester), GlossTopBar.height);
    expect(_shown(tester), 1);
    expect(find.byType(CustomScrollView), findsNothing);
  });
}
