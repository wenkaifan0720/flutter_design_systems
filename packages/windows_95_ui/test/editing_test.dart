// The menu, the handles and the magnifier of a text field.
import 'dart:typed_data';

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTextMagnifier;

import 'app.dart';

const iPhone = TargetPlatformVariant({TargetPlatform.iOS});

void main() {
  useWholePixels();
  late String clipboard;
  late TextEditingController text;
  setUp(() {
    TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .views
        .first
        .physicalSize = const Size(
      800,
      600,
    );
    clipboard = '';
    text = TextEditingController(text: 'Field guide');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          switch (call.method) {
            case 'Clipboard.hasStrings':
              return {'value': clipboard.isNotEmpty};
            case 'Clipboard.getData':
              return {'text': clipboard};
            case 'Clipboard.setData':
              clipboard = (call.arguments as Map)['text'] as String;
          }
          return null;
        });
  });
  tearDown(() => text.dispose());

  final picture = GlobalKey();
  Widget page({
    bool readOnly = false,
    bool obscureText = false,
    bool reduceMotion = false,
    Win95Year year = Win95Year.y1998,
    Locale? locale,
  }) => RepaintBoundary(
    key: picture,
    child: app(
      SizedBox.expand(
        child: ColoredBox(
          color: const Win95Colors.light().face,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 104, 24, 0),
              child: Win95TextField(
                controller: text,
                readOnly: readOnly,
                obscureText: obscureText,
              ),
            ),
          ),
        ),
      ),
      reduceMotion: reduceMotion,
      year: year,
      locale: locale,
    ),
  );

  void select(int from, int to) =>
      text.selection = TextSelection(baseOffset: from, extentOffset: to);

  // Clicks the right button in the field, [words] selected in it.
  Future<Offset> openMenu(
    WidgetTester tester, {
    (int, int) words = (0, 5),
  }) async {
    await tester.tap(find.byType(EditableText), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(seconds: 1));
    select(words.$1, words.$2);
    await tester.pump();
    final at =
        tester.getTopLeft(find.byType(EditableText)) + const Offset(10, 6);
    await tester.tapAt(
      at,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    return at;
  }

  Finder button(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(RawButton));
  List<String> rows(WidgetTester tester, {required bool on}) => [
    for (final element in find.byType(RawButton).evaluate())
      if (((element.widget as RawButton).onPressed != null) == on)
        ?(element.widget as RawButton).semanticLabel,
  ];

  group('on a desktop', () {
    testWidgets('a right click opens the menu at the pointer', (tester) async {
      await tester.pumpWidget(page());
      final at = await openMenu(tester);
      expect(rows(tester, on: true), ['Cut', 'Copy', 'Delete', 'Select All']);
      expect(rows(tester, on: false), ['Undo', 'Paste']);
      final first = tester.getRect(button('Undo'));
      expect(first.topLeft, at + const Offset(3, 3));
      expect(first.size, const Size(86, 17));
      // Two lines of nine pixels between the groups.
      expect(
        tester.getRect(button('Select All')).bottom - first.top,
        6 * 17 + 2 * 9,
      );
    }, variant: desktop);

    testWidgets('it is in the language of the app', (tester) async {
      await tester.pumpWidget(page(locale: const Locale('de')));
      await openMenu(tester);
      final undo = tester.getRect(button('Rückgängig'));
      expect(tester.getRect(button('Ausschneiden')).top, undo.bottom + 9);
    }, variant: desktop);

    testWidgets('its commands do what they say', (tester) async {
      await tester.pumpWidget(page());
      await openMenu(tester);
      await tester.tap(find.text('Cut'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect((text.text, clipboard), (' guide', 'Field'));
      expect(find.text('Cut'), findsNothing);
      // The field keeps the keyboard.
      expect(
        tester
            .state<EditableTextState>(find.byType(EditableText))
            .widget
            .focusNode
            .hasFocus,
        isTrue,
      );

      await openMenu(tester, words: (0, 0));
      expect(rows(tester, on: false), ['Cut', 'Copy', 'Delete']);
      await tester.tap(find.text('Paste'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(text.text, 'Field guide');

      await openMenu(tester, words: (5, 11));
      await tester.tap(find.text('Delete'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect((text.text, clipboard), ('Field', 'Field'));
      await tester.pump(const Duration(seconds: 1));

      await openMenu(tester, words: (0, 0));
      await tester.tap(find.text('Undo'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(text.text, 'Field guide');

      await openMenu(tester, words: (0, 0));
      await tester.tap(find.text('Select All'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(text.selection.textInside(text.text), 'Field guide');
      expect(find.text('Select All'), findsNothing);
      await openMenu(tester, words: (0, 11));
      expect(rows(tester, on: false), contains('Select All'));
    }, variant: desktop);

    testWidgets('an underlined letter chooses its command', (tester) async {
      await tester.pumpWidget(page());
      await openMenu(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT, character: 't');
      await tester.pumpAndSettle();
      expect((text.text, clipboard), (' guide', 'Field'));
      expect(find.text('Cut'), findsNothing);
    }, variant: desktop);

    testWidgets('Escape closes it', (tester) async {
      await tester.pumpWidget(page());
      await openMenu(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Cut'), findsNothing);
      expect(text.selection.textInside(text.text), 'Field');
    }, variant: desktop);

    testWidgets('a text that can only be read is copied', (tester) async {
      clipboard = 'A';
      await tester.pumpWidget(page(readOnly: true));
      await openMenu(tester);
      expect(rows(tester, on: true), ['Copy', 'Select All']);
    }, variant: desktop);

    testWidgets('a password is neither cut nor copied', (tester) async {
      await tester.pumpWidget(page(obscureText: true));
      await openMenu(tester);
      expect(rows(tester, on: true), ['Delete', 'Select All']);
    }, variant: desktop);

    testWidgets('it slides out of the pointer, and is there at once in 1995 '
        'and with Reduce Motion', (tester) async {
      Future<int> half() async {
        await tester.tapAt(
          tester.getTopLeft(find.byType(EditableText)) + const Offset(10, 6),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 82));
        // Black, as its words and its edge are.
        final pixels = await _pixelsOf(tester, picture);
        final bottom = pixels.lastIndexWhere((color) => color == 0xFF000000);
        return bottom ~/ tester.view.physicalSize.width;
      }

      await tester.pumpWidget(page());
      await tester.tap(
        find.byType(EditableText),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(seconds: 1));
      final sliding = await half();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(page(reduceMotion: true));
      await tester.tap(
        find.byType(EditableText),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(seconds: 1));
      final still = await half();
      expect(still - sliding, closeTo(63, 8));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(page(year: Win95Year.y1995));
      await tester.tap(
        find.byType(EditableText),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(await half(), still);
    }, variant: desktop);
  });

  // Chooses the first word as a finger does there.
  Future<void> chooseWord(WidgetTester tester) async {
    final word =
        tester.getTopLeft(find.byType(EditableText)) + const Offset(14, 8);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await tester.tapAt(word);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(word);
    } else {
      await tester.longPressAt(word);
    }
    await tester.pumpAndSettle();
  }

  group('on a phone', () {
    const phones = TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    });

    testWidgets('a word has a bar above it, for a finger', (tester) async {
      await tester.pumpWidget(page());
      await chooseWord(tester);
      expect(text.selection.textInside(text.text), 'Field');
      final copy = tester.getRect(button('Copy'));
      expect(copy.height, greaterThanOrEqualTo(40));
      expect(copy.width, greaterThanOrEqualTo(40));
      expect(
        copy.bottom,
        lessThan(tester.getRect(find.byType(Win95TextField)).top),
      );
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(clipboard, 'Field');
      expect(find.text('Copy'), findsNothing);
    }, variant: phones);

    testWidgets('what has no room in the bar is a page further', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(240, 400);
      await tester.pumpWidget(page());
      await chooseWord(tester);
      final words = RawWidgetsLocalizations.of(
        tester.element(find.byType(Win95TextField)),
      );
      expect(find.text('Cut'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(words.nextPageTooltip));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(words.previousPageTooltip), findsOneWidget);
    }, variant: phones);

    testWidgets('a handle takes the end of the selection along', (
      tester,
    ) async {
      await tester.pumpWidget(page());
      await chooseWord(tester);
      final line = tester.getRect(find.byType(EditableText));
      final end = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable
          .getEndpointsForSelection(text.selection)
          .last
          .point;
      // Below the letters, where its thumb is.
      final finger = await tester.startGesture(
        Offset(line.left + end.dx, line.bottom + 14),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await finger.moveBy(const Offset(30, 0));
      await tester.pump();
      await finger.moveBy(const Offset(60, 0));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(RawTextMagnifier), findsOneWidget);
      await finger.up();
      await tester.pumpAndSettle();
      expect(text.selection.textInside(text.text), 'Field guide');
      expect(find.byType(RawTextMagnifier), findsNothing);
    }, variant: phones);

    for (final ratio in [1.0, 1.25, 1.5, 2.0, 2.625, 3.0]) {
      testWidgets('bar and handles stand on whole pixels at $ratio', (
        tester,
      ) async {
        tester.view
          ..physicalSize = Size(
            (390 * ratio).floorToDouble(),
            (420 * ratio).floorToDouble(),
          )
          ..devicePixelRatio = ratio;
        await tester.pumpWidget(page());
        await chooseWord(tester);
        final c = const Win95Colors.light();
        final known = {
          for (final color in [
            c.face, c.light, c.innerLight, c.shadow, c.darkShadow, //
            c.field, c.fieldText, c.text, c.selection, c.onSelection,
            // Selected letters are the others turned round.
            const Color(0xFFFFFFFF), const Color(0xFF000000),
          ])
            color.toARGB32(),
        };
        var pixels = await _pixelsOf(tester, picture);
        if (defaultTargetPlatform == TargetPlatform.android) {
          // The computer that runs the test draws a rim round the letters that
          // Android doesn't: only what is below them is looked at.
          final below = tester.getRect(find.byType(EditableText)).bottom;
          pixels = pixels.sublist(
            (below * ratio).ceil() * tester.view.physicalSize.width.toInt(),
          );
        }
        final others = pixels.toSet().difference(known);
        expect(others.map((color) => color.toRadixString(16)), isEmpty);
      }, variant: phones);
    }
  });

  testWidgets('from right to left the bar begins at the right', (tester) async {
    await tester.pumpWidget(
      Win95App(
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: Align(
          alignment: Alignment.center,
          child: Win95TextField(controller: text),
        ),
      ),
    );
    final word =
        tester.getTopRight(find.byType(EditableText)) + const Offset(-14, 8);
    await tester.longPressAt(word);
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Cut')).dx,
      greaterThan(tester.getCenter(find.text('Copy')).dx),
    );
  }, variant: phone);
}

// The colours of the picture at [key], row by row.
Future<List<int>> _pixelsOf(WidgetTester tester, GlobalKey key) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = (await tester.runAsync(() async {
    final image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  }))!;
  return [
    for (final color in Uint32List.sublistView(data))
      // From RGBA to ARGB.
      0xFF000000 |
          (color & 0xFF) << 16 |
          (color & 0xFF00) |
          (color >> 16 & 0xFF),
  ];
}
