// The quiet act (FrostedButton.quiet): its word alone on the page at rest;
// the glass act's pane forms under a pointer, the keyboard or a press and
// melts as they leave, never an Opacity over its blur. It stands as tall as
// the other acts and is read out as one.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void _tap() {}

Future<void> _app(
  WidgetTester t,
  Widget child, {
  FrostedThemeData? theme,
}) async {
  t.view.physicalSize = const Size(800, 600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: FrostedScaffold(
        scroll: false,
        body: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              FrostedButton.glass(onPressed: _tap, child: const Text('Back')),
              child,
            ],
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder get _quiet => find.ancestor(
  of: find.text('Skip for now'),
  matching: find.byType(FrostedButton),
);

/// How far the quiet act's pane has formed: null where none is drawn.
double? _formed(WidgetTester t) {
  final glass = find.descendant(
    of: _quiet,
    matching: find.byType(FrostedGlass),
  );
  if (glass.evaluate().isEmpty) return null;
  final p = find.ancestor(
    of: glass.first,
    matching: find.byType(FrostedPresence),
  );
  return t.widget<FrostedPresence>(p.first).value;
}

bool _blurUnderFade(WidgetTester t) {
  var found = false;
  for (final e
      in find
          .descendant(of: _quiet, matching: find.byType(BackdropFilter))
          .evaluate()) {
    RenderObject? p = e.renderObject!.parent;
    while (p != null) {
      if (p is RenderOpacity && p.opacity < 1) found = true;
      if (p is RenderAnimatedOpacity && p.opacity.value < 1) found = true;
      p = p.parent;
    }
  }
  return found;
}

Widget _quietAct({VoidCallback? onPressed = _tap}) => FrostedButton.quiet(
  onPressed: onPressed,
  child: const Text('Skip for now'),
);

void main() {
  for (final dark in [false, true]) {
    final theme = dark
        ? FrostedThemeData.opal(Brightness.dark)
        : FrostedThemeData.opal();
    final mode = dark ? 'night' : 'day';

    testWidgets(
      '$mode: no pane at rest; a pointer forms it, leaving melts it',
      (t) async {
        await _app(t, _quietAct(), theme: theme);
        expect(_formed(t), isNull, reason: 'no pane at rest');
        expect(find.text('Skip for now'), findsOneWidget);
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(t.getCenter(find.text('Skip for now')));
        await t.pump();
        await t.pump(const Duration(milliseconds: 40));
        final mid = _formed(t);
        expect(mid, isNotNull);
        expect(mid, inExclusiveRange(0, 1), reason: 'the frost forms');
        expect(_blurUnderFade(t), isFalse);
        await t.pumpAndSettle();
        expect(_formed(t), 1);
        await mouse.moveTo(Offset.zero);
        await t.pump();
        await t.pump(const Duration(milliseconds: 40));
        expect(_formed(t), inExclusiveRange(0, 1), reason: 'the frost melts');
        await t.pumpAndSettle();
        expect(_formed(t), isNull);
      },
    );

    testWidgets('$mode: the keyboard forms it; a tap leaves none behind', (
      t,
    ) async {
      await _app(t, _quietAct(), theme: theme);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(_formed(t), 1, reason: 'held by the keyboard');
      // A touch presses it (the pane formed while held) and lets go.
      final finger = await t.startGesture(
        t.getCenter(find.text('Skip for now')),
      );
      await t.pumpAndSettle();
      expect(_formed(t), 1);
      await finger.up();
      await t.pumpAndSettle();
      expect(_formed(t), isNull, reason: 'a touch leaves no pane behind');
    });
  }

  testWidgets('as tall as the glass act beside it, and read out as a button', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _app(t, _quietAct());
    final glass = t.getSize(find.byType(FrostedButton).first);
    final quiet = t.getSize(_quiet);
    expect(quiet.height, glass.height);
    expect(
      t.getSemantics(find.text('Skip for now')),
      matchesSemantics(
        label: 'Skip for now',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('out of use: no pane under a pointer, its word dimmed once', (
    t,
  ) async {
    await _app(t, _quietAct(onPressed: null));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: t.getCenter(find.text('Skip for now')));
    await t.pumpAndSettle();
    expect(_formed(t), isNull);
    final dims = find.ancestor(
      of: find.text('Skip for now'),
      matching: find.byType(FrostedDim),
    );
    expect(
      dims.evaluate().where((e) => (e.widget as FrostedDim).off).length,
      1,
    );
  });

  testWidgets('under FrostedMotion.still it forms at once', (t) async {
    await _app(
      t,
      _quietAct(),
      theme: FrostedThemeData.opal().copyWith(motion: FrostedMotion.still),
    );
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: t.getCenter(find.text('Skip for now')));
    await t.pump();
    await t.pump();
    expect(_formed(t), 1);
  });
}
