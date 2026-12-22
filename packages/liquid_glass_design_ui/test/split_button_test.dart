import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawPlatformScope;

// The split button, a design of our own: an action and an arrow on one capsule of glass, the menu unfolding out of it.
void main() {
  Future<void> show(
    WidgetTester t,
    Widget home, {
    TextDirection way = TextDirection.ltr,
    Size size = const Size(400, 600),
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => Directionality(
          textDirection: way,
          child: GlassScope(child: child!),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  late List<String> done;
  Widget reply({VoidCallback? onPressed, bool items = true}) => Center(
    child: GlassSplitButton(
      label: const Text('Reply'),
      onPressed: onPressed ?? () => done.add('reply'),
      items: [
        if (items)
          GlassMenuItem(label: 'Reply All', onSelected: () => done.add('all')),
        if (items)
          GlassMenuItem(
            label: 'Forward',
            onSelected: () => done.add('forward'),
          ),
      ],
    ),
  );

  setUp(() => done = []);

  testWidgets(
    'a tap on the action runs it; a tap on the arrow opens the menu, whose rows run theirs',
    (t) async {
      await show(t, reply());
      await t.tap(find.text('Reply'));
      await t.pumpAndSettle();
      expect(done, ['reply']);
      expect(find.text('Forward'), findsNothing);
      final box = t.getRect(find.byType(GlassSplitButton));
      await t.tapAt(box.centerRight - const Offset(14, 0));
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsOneWidget);
      await t.tap(find.text('Forward'));
      await t.pumpAndSettle();
      expect(done, ['reply', 'forward']);
      expect(find.text('Forward'), findsNothing);
    },
  );

  testWidgets(
    'one capsule: the action, a hairline, the arrow; 34 high at the medium size; the arrow at the start right to left',
    (t) async {
      await show(t, reply());
      final box = t.getRect(find.byType(GlassSplitButton)),
          words = t.getRect(find.text('Reply'));
      expect(box.height, 34);
      expect(words.left - box.left, 12);
      expect(box.right - words.right, greaterThan(40));
      await show(t, reply(), way: TextDirection.rtl);
      final rtl = t.getRect(find.byType(GlassSplitButton)),
          rtlWords = t.getRect(find.text('Reply'));
      expect(rtl.right - rtlWords.right, 12);
    },
  );

  testWidgets(
    'under a pointer, on a desktop a half shows a capsule 4 in from its edges as a button of a group does, at once and jumping; on an iPad nothing',
    (t) async {
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      Iterable<ShapeDecoration> paints() => t
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>()
          .where(
            (paint) =>
                paint.shape is StadiumBorder && (paint.color?.a ?? 0) > 0,
          );
      Finder wash() => find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is ShapeDecoration &&
            paints().contains(w.decoration),
      );
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        final desk = platform == TargetPlatform.macOS;
        await mouse.moveTo(Offset.zero);
        await show(
          t,
          RawPlatformScope(platform: platform, child: reply()),
          size: desk ? const Size(400, 600) : const Size(1024, 768),
        );
        expect(paints(), isEmpty, reason: '$platform');
        final halves = find.descendant(
          of: find.byType(GlassSplitButton),
          matching: find.byType(RawButton),
        );
        final action = t.getRect(halves.at(0)), arrow = t.getRect(halves.at(1));
        await mouse.moveTo(action.center);
        await t.pump();
        if (!desk) {
          await t.pumpAndSettle();
          expect(paints(), isEmpty, reason: 'an iPad marks no half');
          continue;
        }
        // A 4.6 % black on light glass.
        expect(paints().single.color!.a, moreOrLessEquals(.046, epsilon: 1e-3));
        expect(
          t.getRect(wash()),
          rectMoreOrLessEquals(action.deflate(4), epsilon: .01),
        );
        await mouse.moveTo(arrow.center);
        await t.pump();
        expect(
          t.getRect(wash()),
          rectMoreOrLessEquals(arrow.deflate(4), epsilon: .01),
          reason: 'it jumps',
        );
        await mouse.moveTo(Offset.zero);
        await t.pumpAndSettle();
        expect(paints(), isEmpty);
      }
    },
  );

  testWidgets(
    'a screen reader hears the action by its words; off, the action does nothing and the arrow still opens the menu',
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t, reply());
      expect(
        t.getSemantics(find.text('Reply')),
        isSemantics(
          label: 'Reply',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      await show(
        t,
        Center(
          child: GlassSplitButton(
            label: const Text('Reply'),
            onPressed: null,
            items: [
              GlassMenuItem(
                label: 'Forward',
                onSelected: () => done.add('forward'),
              ),
            ],
          ),
        ),
      );
      await t.tap(find.text('Reply'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(done, isEmpty);
      final box = t.getRect(find.byType(GlassSplitButton));
      await t.tapAt(box.centerRight - const Offset(14, 0));
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets('a slow tap on the action runs it and opens nothing', (t) async {
    await show(t, reply());
    final hold = await t.startGesture(t.getCenter(find.text('Reply')));
    await t.pump(const Duration(milliseconds: 300));
    await hold.up();
    await t.pumpAndSettle();
    expect(done, ['reply']);
    expect(find.text('Forward'), findsNothing);
  });

  // The row that has the keyboard, and whether the focus is within a finder.
  bool focusIn(Finder f) {
    final node = FocusManager.instance.primaryFocus;
    return node?.context != null &&
        find
            .descendant(of: f, matching: find.byWidget(node!.context!.widget))
            .evaluate()
            .isNotEmpty;
  }

  Finder rowOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(GlassRow));

  testWidgets(
    'the keys: Tab goes to the action, then the arrow; Enter on the arrow opens on the first row; Escape gives the arrow the focus back',
    (t) async {
      await show(t, reply());
      final halves = find.descendant(
            of: find.byType(GlassSplitButton),
            matching: find.byType(RawButton),
          ),
          action = halves.at(0),
          arrow = halves.at(1);
      expect(halves, findsNWidgets(2));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(focusIn(action), isTrue, reason: 'the glass is no Tab stop');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(done, ['reply'], reason: 'Enter on the action runs it');
      expect(find.text('Forward'), findsNothing);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(focusIn(arrow), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(
        focusIn(rowOf('Reply All')),
        isTrue,
        reason: 'the keyboard starts on the first row',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsNothing);
      expect(
        focusIn(arrow),
        isTrue,
        reason: 'Escape gives the focus back to the arrow',
      );
      // Down on the action opens it too, and gives the focus back to the action.
      await t.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shift);
      expect(focusIn(action), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(focusIn(rowOf('Reply All')), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(done, ['reply', 'forward']);
      expect(focusIn(action), isTrue);
    },
  );

  testWidgets(
    'a click on the arrow opens the menu with no row marked, though Flutter counts a mouse as the keyboard\'s',
    (t) async {
      await show(t, reply());
      final arrow = find
          .descendant(
            of: find.byType(GlassSplitButton),
            matching: find.byType(RawButton),
          )
          .at(1);
      await t.tap(arrow, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(
        FocusManager.instance.highlightMode,
        FocusHighlightMode.traditional,
      );
      expect(find.text('Forward'), findsOneWidget);
      expect(focusIn(rowOf('Reply All')), isFalse);
      expect(focusIn(rowOf('Forward')), isFalse);
    },
  );

  testWidgets(
    'a screen reader hears the arrow as a button, More options, whose tap opens the menu',
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t, reply());
      final arrow = find.bySemanticsLabel('More options');
      expect(arrow, findsOneWidget);
      expect(
        t.getSemantics(arrow),
        isSemantics(
          label: 'More options',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      t.semantics.tap(find.semantics.byLabel('More options'));
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets(
    'on clear glass its words are white where the glass turns dark: with less transparency or more contrast, as a button\'s',
    (t) async {
      Color ink() => t
          .widget<RichText>(
            find.descendant(
              of: find.text('Reply'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      Widget clear({bool dense = false}) => GlassScope(
        reduceTransparency: dense,
        child: Center(
          child: GlassSplitButton(
            label: const Text('Reply'),
            kind: GlassKind.clear,
            brightness: Brightness.light,
            onPressed: () {},
            items: [GlassMenuItem(label: 'Forward', onSelected: () {})],
          ),
        ),
      );
      await show(t, clear());
      expect(ink(), const Color(0xFF000000));
      await show(t, clear(dense: true));
      expect(ink(), const Color(0xFFFFFFFF));
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await show(t, clear());
      expect(ink(), const Color(0xFFFFFFFF));
    },
  );
}
