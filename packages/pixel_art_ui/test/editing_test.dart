import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart' show RawTextMagnifier;

// A box's place on the screen, its transforms applied.
Rect onScreen(WidgetTester tester, Finder finder) {
  final box = tester.renderObject(finder) as RenderBox;
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

Future<TextEditingController> field(
  WidgetTester tester, {
  EditableTextContextMenuBuilder? menu = PixelTextContextMenu.editable,
}) async {
  final controller = TextEditingController(text: 'Studio map notes');
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    PixelApp(
      home: Center(
        child: SizedBox(
          width: 300,
          child: PixelTextField(
            controller: controller,
            contextMenuBuilder: menu,
          ),
        ),
      ),
    ),
  );
  return controller;
}

void main() {
  group('on a phone', () {
    for (final dpr in [1.0, 2.0, 3.0]) {
      testWidgets('menu and handles keep their size at DPR $dpr', (
        tester,
      ) async {
        tester.view.devicePixelRatio = dpr;
        addTearDown(tester.view.reset);
        final controller = await field(tester);
        await tester.longPress(find.byType(EditableText));
        await tester.pumpAndSettle();
        expect(controller.selection.isCollapsed, isFalse);
        expect(find.byType(PixelMenuWindow), findsOneWidget);
        final copy = onScreen(tester, find.text('Copy'));
        final box = onScreen(tester, find.byType(EditableText));
        // The text's line height, at every ratio.
        expect(copy.height, 24);
        // The menu stands over the field.
        expect(copy.bottom, lessThanOrEqualTo(box.top));
        final handles = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Handle',
        );
        expect(handles, findsNWidgets(2));
        for (final handle in handles.evaluate()) {
          final mark = onScreen(tester, find.byWidget(handle.widget));
          // 8 by 11 art pixels, hanging from the line's foot.
          expect(mark.size, const Size(16, 22));
          expect(mark.top, box.bottom);
        }
        await tester.tap(find.text('Select all'));
        await tester.pumpAndSettle();
        expect(
          controller.selection.textInside(controller.text),
          controller.text,
        );
      }, variant: TargetPlatformVariant.only(TargetPlatform.android));
    }

    testWidgets('on iOS the handles are bars the line tall', (tester) async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await field(tester);
      // A hold puts the caret at the finger there; two taps select the word.
      await tester.tap(find.byType(EditableText));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      final handles = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_Handle',
      );
      expect(handles, findsNWidgets(2));
      final field0 = onScreen(tester, find.byType(EditableText));
      final marks = [
        for (final h in handles.evaluate())
          onScreen(tester, find.byWidget(h.widget)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      // The start's key over the line, its stem down to the line's foot;
      // the end's stem from the line's top, its key under it.
      expect(marks.first.bottom, field0.bottom);
      expect(marks.last.bottom, greaterThan(field0.bottom));
      expect(marks.first.width, 12);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('no menu when the field asks for none', (tester) async {
      await field(tester, menu: null);
      await tester.longPress(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(find.byType(PixelMenuWindow), findsNothing);
      expect(find.text('Copy'), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  testWidgets('on a desktop the menu is a column at the pointer', (
    tester,
  ) async {
    final controller = await field(tester);
    final at = tester.getCenter(find.byType(EditableText));
    await tester.tapAt(at, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.byType(PixelMenuWindow), findsOneWidget);
    final rows = [
      for (final label
          in find
              .descendant(
                of: find.byType(PixelMenuWindow),
                matching: find.byType(Text),
              )
              .evaluate())
        onScreen(tester, find.byWidget(label.widget)),
    ];
    expect(rows.length, greaterThanOrEqualTo(2));
    // One under another, their words lined up.
    expect(rows.last.top, greaterThan(rows.first.bottom - 1));
    expect(rows.last.left, rows.first.left);
    // A press runs the entry and closes the menu.
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(controller.selection.isValid, isTrue);
    expect(find.byType(PixelMenuWindow), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  group('the lens', () {
    Future<Widget?> lensOn(WidgetTester tester, TargetPlatform platform) async {
      debugDefaultTargetPlatformOverride = platform;
      Widget? lens;
      final info = ValueNotifier(MagnifierInfo.empty);
      addTearDown(info.dispose);
      await tester.pumpWidget(
        PixelApp(
          home: Builder(
            builder: (context) {
              lens = PixelTextMagnifier.configuration.magnifierBuilder(
                context,
                MagnifierController(),
                info,
              );
              return const SizedBox();
            },
          ),
        ),
      );
      debugDefaultTargetPlatformOverride = null;
      return lens;
    }

    testWidgets('on a phone: twice the size, square', (tester) async {
      final lens = await lensOn(tester, TargetPlatform.android);
      expect(lens, isA<RawTextMagnifier>());
      final raw = lens! as RawTextMagnifier;
      expect(raw.magnificationScale, 2);
      expect(raw.size, const Size(80, 40));
      final shape = raw.decoration!.shape as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.zero);
    });

    testWidgets('on a phone the engine enlarges it sharp, unsmoothed', (
      tester,
    ) async {
      final info = ValueNotifier(
        const MagnifierInfo(
          globalGesturePosition: Offset(120, 200),
          caretRect: Rect.fromLTWH(119, 190, 2, 20),
          fieldBounds: Rect.fromLTWH(20, 180, 300, 40),
          currentLineBoundaries: Rect.fromLTWH(20, 190, 300, 20),
        ),
      );
      addTearDown(info.dispose);
      final controller = MagnifierController();
      await tester.pumpWidget(
        PixelApp(
          home: Builder(
            builder: (context) => Stack(
              children: [
                PixelTextMagnifier.configuration.magnifierBuilder(
                  context,
                  controller,
                  info,
                )!,
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final filters = [
        for (final layer in tester.layers)
          if (layer case final BackdropFilterLayer backdrop) backdrop.filter,
      ];
      expect(filters, hasLength(1));
      expect(filters.single.toString(), endsWith('FilterQuality.none)'));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('none on a desktop', (tester) async {
      expect(await lensOn(tester, TargetPlatform.windows), isNull);
    });
  });
}
