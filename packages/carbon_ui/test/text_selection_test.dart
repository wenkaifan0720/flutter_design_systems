import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:carbon_ui/src/carbon/parts/menu.dart';

Future<TextEditingController> _pump(WidgetTester tester) async {
  final c = TextEditingController(text: 'Select some words here');
  addTearDown(c.dispose);
  await tester.pumpWidget(
    CarbonApp(
      home: Center(
        child: SizedBox(
          width: 320,
          child: CarbonTextField(controller: c, labelText: 'Note'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

Offset _onWords(WidgetTester tester) {
  final box = tester.getRect(find.byType(EditableText).first);
  return Offset(box.left + 115, box.center.dy);
}

void main() {
  testWidgets(
    'a double tap on a phone shows the look\'s bar, and Copy copies',
    (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final c = await _pump(tester);
      final at = _onWords(tester);
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      expect(find.byType(CarbonTextSelectionMenu), findsOneWidget);
      // The bar stands above the field, on one line.
      final copy = find.descendant(
        of: find.byType(CarbonTextSelectionMenu),
        matching: find.text('Copy'),
      );
      final cut = find.descendant(
        of: find.byType(CarbonTextSelectionMenu),
        matching: find.text('Cut'),
      );
      expect(tester.getCenter(copy).dy, tester.getCenter(cut).dy);
      expect(
        tester.getBottomLeft(copy).dy,
        lessThan(tester.getTopLeft(find.byType(EditableText).first).dy),
      );
      final word = c.selection.textInside(c.text);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, [word]);
      expect(find.byType(CarbonTextSelectionMenu), findsNothing);
    },
  );

  testWidgets('a right click on a desktop shows the look\'s list', (
    tester,
  ) async {
    await _pump(tester);
    final g = await tester.startGesture(
      _onWords(tester),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await g.up();
    await tester.pumpAndSettle();
    expect(find.byType(CarbonTextSelectionMenu), findsOneWidget);
    final cut = find.descendant(
      of: find.byType(CarbonTextSelectionMenu),
      matching: find.text('Cut'),
    );
    final copy = find.descendant(
      of: find.byType(CarbonTextSelectionMenu),
      matching: find.text('Copy'),
    );
    // A column of rows.
    expect(tester.getTopLeft(copy).dy, greaterThan(tester.getTopLeft(cut).dy));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the look\'s handles on a phone, none on a desktop', (
    tester,
  ) async {
    await _pump(tester);
    final controls = tester
        .widget<EditableText>(find.byType(EditableText).first)
        .selectionControls;
    expect(
      identical(controls, CarbonTextSelectionControls.touch),
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.fuchsia ||
        TargetPlatform.iOS => true,
        _ => false,
      },
      reason: '$defaultTargetPlatform',
    );
  }, variant: TargetPlatformVariant.all());

  testWidgets('a long press dragged on a phone shows the look\'s lens', (
    tester,
  ) async {
    await _pump(tester);
    final g = await tester.startGesture(_onWords(tester));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await g.moveBy(const Offset(12, 0));
    await tester.pumpAndSettle();
    expect(find.byType(CarbonTextMagnifier), findsOneWidget);
    await g.up();
    await tester.pumpAndSettle();
    expect(find.byType(CarbonTextMagnifier), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'a bar too wide for a phone pages, by controls a screen reader names',
    (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(640, 640);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await _pump(tester);
      final at = _onWords(tester);
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      final cut = find.descendant(
        of: find.byType(CarbonTextSelectionMenu),
        matching: find.text('Cut'),
      );
      expect(cut, findsOneWidget);
      expect(find.bySemanticsLabel('Previous page'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pumpAndSettle();
      // The first page's items leave the bar; the way back comes in.
      expect(cut, findsNothing);
      expect(find.bySemanticsLabel('Previous page'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Previous page'));
      await tester.pumpAndSettle();
      expect(cut, findsOneWidget);
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'a drag that starts 20 px off a handle, inside its 48 px target, moves it',
    (tester) async {
      // Beside the handle and below it. Above it is the line it marks, the
      // field's, as on TextField.
      for (final off in const [Offset(20, 0), Offset(-20, 0), Offset(0, 20)]) {
        final c = await _pump(tester);
        final at = _onWords(tester);
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 60));
        await tester.tapAt(at);
        await tester.pumpAndSettle();
        final word = c.selection;
        expect(word.isCollapsed, isFalse);
        // Each handle's drag area: the overlay's box round the one the look
        // draws in.
        final areas = find.descendant(
          of: find.byType(CompositedTransformFollower),
          matching: find.byWidgetPredicate(
            (w) => w is RawGestureDetector && w.child is Padding,
          ),
        );
        expect(areas, findsNWidgets(2));
        final handles = [
          for (var i = 0; i < 2; i++)
            (
              area: tester.getRect(areas.at(i)),
              drawn:
                  (tester.widget<RawGestureDetector>(areas.at(i)).child!
                          as Padding)
                      .padding
                      .resolve(TextDirection.ltr)
                      .deflateRect(tester.getRect(areas.at(i))),
            ),
        ]..sort((a, b) => a.drawn.center.dx.compareTo(b.drawn.center.dx));
        final end = handles.last;
        expect(end.area.width, greaterThanOrEqualTo(48));
        expect(end.area.height, greaterThanOrEqualTo(48));
        final g = await tester.startGesture(end.drawn.center + off);
        for (var i = 0; i < 6; i++) {
          await g.moveBy(const Offset(12, 0));
          await tester.pump();
        }
        await g.up();
        await tester.pumpAndSettle();
        expect(c.selection.end, greaterThan(word.end), reason: '$off');
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'on a phone the bar keeps clear of the field\'s frame and its focus border',
    (tester) async {
      await _pump(tester);
      final at = _onWords(tester);
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      final menu = find.descendant(
        of: find.byType(CarbonTextSelectionMenu),
        matching: find.byType(CarbonPanel),
      );
      expect(menu, findsOneWidget);
      final frame = tester.getRect(
        find
            .ancestor(
              of: find.byType(EditableText),
              matching: find.byType(CarbonFocusBorder),
            )
            .first,
      );
      expect(
        tester.getRect(menu).bottom,
        lessThanOrEqualTo(frame.top),
        reason: '$defaultTargetPlatform',
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
