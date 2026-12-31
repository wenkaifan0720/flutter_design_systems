import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// What the page has lent to a menu can't be asked for otherwise.
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/source.dart' show SourceBox;
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

import 'support/stint.dart';

/// On a phone and an iPad a button turns into its menu, as on iOS, and does not stay behind it. The button for the filters is glass, as the
/// search beside it is.
void main() {
  setUpAll(loadFaces);
  const w = StintWords();

  Future<void> open(WidgetTester tester, String link, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$link'));
    await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  /// The groups of buttons that stand on the page now.
  Iterable<GlassBarItem> buttons(WidgetTester tester) => tester.widgetList<GlassButtonGroup>(find.byType(GlassButtonGroup)).expand((group) => group.items);

  /// Whether something on the page isn't drawn there now, but in what has come out of it.
  bool lent(WidgetTester tester) => tester.allRenderObjects.whereType<SourceBox>().any((box) => box.lent);

  /// Until a menu is out, or back: the sign of an agent at work never comes to rest.
  Future<void> goOn(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final size in const [Size(402, 874), Size(834, 1194)]) {
    for (final link in ['today', 'tasks', 'projects', 'project&id=guide', 'chats', 'chat', 'time', 'settings', 'detail']) {
      testWidgets('no button of the bar on $link stays behind its menu, ${size.width}', (tester) async {
        await open(tester, 'page=$link', size);
        final labels = {
          for (final item in buttons(tester))
            if (item.menu == null && item.onPressed != null) ?item.semanticLabel,
        };
        expect(labels, isNotEmpty);
        for (final label in labels) {
          await tester.pumpWidget(const SizedBox());
          await open(tester, 'page=$link', size);
          final button = find.bySemanticsLabel(label).hitTestable();
          if (button.evaluate().isEmpty) continue;
          await tester.tap(button.first, kind: PointerDeviceKind.touch);
          await goOn(tester);
          // A menu that is laid over a button from outside takes it off the page.
          final over = tester.widgetList<GlassMenu>(find.byType(GlassMenu)).any((menu) => menu.child is SizedBox);
          expect(lent(tester), over, reason: '“$label” stays behind the menu it opens');
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }

    testWidgets('the menu of a chat comes out of its dots and does what it says, ${size.width}', (tester) async {
      await open(tester, 'page=chat', size);
      await tester.tap(find.bySemanticsLabel(w.more).hitTestable().first);
      await tester.pumpAndSettle(const Duration(milliseconds: 50), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5));
      expect(lent(tester), isTrue);
      await tester.tap(find.text(w.deleteChat).hitTestable());
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(w.deleteChat).hitTestable(), findsNothing);
      expect(lent(tester), isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('the face of who does a task turns into the menu that gives it to somebody else, ${size.width}', (tester) async {
      await open(tester, 'page=tasks', size);
      final faces = find.bySemanticsLabel(RegExp(RegExp.escape(w.whoDoesIt('|').split('|').last))).hitTestable();
      await tester.tap(faces.first);
      await goOn(tester);
      expect(find.byType(GlassMenu).evaluate().where((it) => (it.widget as GlassMenu).child is SizedBox), hasLength(1));
      expect(lent(tester), isTrue);
      expect(tester.getTopLeft(find.text(w.agentsTitle).hitTestable()).dy, lessThan(tester.getTopLeft(find.text(w.people).hitTestable()).dy));
      await tester.tapAt(Offset(size.width / 2, size.height - 8));
      await goOn(tester);
      expect(lent(tester), isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('the menu of a chat opens in a wide window and does what it says', (tester) async {
    await open(tester, 'page=chat', const Size(1440, 874));
    await tester.tap(find.bySemanticsLabel(w.more).hitTestable().first);
    await tester.pumpAndSettle(const Duration(milliseconds: 50), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5));
    // A Mac's menu leaves its button where it is.
    expect(lent(tester), isFalse);
    await tester.tap(find.text(w.deleteChat).hitTestable());
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(w.deleteChat).hitTestable(), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the filters are glass beside the search, and as high', (tester) async {
    await open(tester, 'page=tasks', const Size(402, 874));
    final key = find.ancestor(of: find.bySemanticsLabel(w.filters), matching: find.byType(GlassButton));
    expect(tester.getSize(key.first).height, moreOrLessEquals(tester.getSize(find.byType(GlassSearchField)).height, epsilon: .5));
    // Nothing between the page and the key takes the glass off it.
    final off = find.ancestor(of: key.first, matching: find.byWidgetPredicate((widget) => widget is GlassSettings && widget.glass == false));
    expect(find.descendant(of: find.byType(StintLiquidGlassDesign), matching: off), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
