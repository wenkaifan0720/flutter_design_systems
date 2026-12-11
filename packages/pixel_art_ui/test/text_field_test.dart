// The editable pixel text: typing, the caret, selection, the clipboard, an
// input method's composing range, right to left, and the glyphs' origin on
// the device grid at every density.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    PixelApp(
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(13.3),
            child: SizedBox(width: 301.7, child: child),
          ),
        ),
      ),
    );

RenderEditable _editable(WidgetTester tester) =>
    tester.allRenderObjects.whereType<RenderEditable>().first;

void main() {
  setUpAll(pixelLoadFonts);

  testWidgets('types, moves the caret and deletes', (tester) async {
    final words = TextEditingController();
    addTearDown(words.dispose);
    await tester.pumpWidget(
      _host(PixelTextField(controller: words, labelText: 'Task')),
    );
    await tester.enterText(find.byType(EditableText), 'Studio');
    expect(words.text, 'Studio');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(words.selection, const TextSelection.collapsed(offset: 4));
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(words.text, 'Stuio');
  });

  testWidgets('the caret is one art pixel wide, square and steady', (
    tester,
  ) async {
    for (final dpr in [1.0, 2.0, 2.625, 3.0]) {
      tester.view.devicePixelRatio = dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(const PixelTextField(autofocus: true)));
      await tester.pump();
      final editable = _editable(tester);
      final grid = PixelGrid(devicePixelRatio: dpr);
      // The editable is laid out in device pixels inside its device box.
      expect(
        editable.cursorWidth,
        grid.devicePixels.toDouble(),
        reason: 'dpr $dpr',
      );
      expect(editable.cursorRadius ?? Radius.zero, Radius.zero);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.cursorOpacityAnimates, isFalse);
    }
  });

  testWidgets(
    'the caret sits on whole device pixels at every density',
    variant: TargetPlatformVariant.all(),
    (tester) async {
      for (final dpr in [1.0, 1.25, 1.5, 2.0, 2.5, 2.625, 3.0, 3.5]) {
        tester.view.devicePixelRatio = dpr;
        addTearDown(tester.view.reset);
        final words = TextEditingController(text: 'Map');
        addTearDown(words.dispose);
        await tester.pumpWidget(
          _host(PixelTextField(controller: words, autofocus: true)),
        );
        await tester.pump();
        final editable = _editable(tester);
        for (final at in [0, 1, 3]) {
          final caret = editable.getLocalRectForCaret(TextPosition(offset: at));
          final left = editable.localToGlobal(caret.topLeft) * dpr;
          final right = editable.localToGlobal(caret.topRight) * dpr;
          expect(
            left.dx,
            closeTo(left.dx.roundToDouble(), 1e-3),
            reason: 'dpr $dpr at $at',
          );
          expect(
            right.dx - left.dx,
            closeTo(PixelGrid(devicePixelRatio: dpr).devicePixels, 1e-3),
          );
        }
      }
    },
  );

  testWidgets('a text area wraps, takes new lines and keeps its caret on '
      'the grid', (tester) async {
    for (final dpr in [1.0, 2.0, 2.625, 3.5]) {
      tester.view.devicePixelRatio = dpr;
      addTearDown(tester.view.reset);
      final words = TextEditingController();
      addTearDown(words.dispose);
      await tester.pumpWidget(
        _host(PixelTextField(controller: words, minLines: 3, maxLines: 5)),
      );
      await tester.enterText(
        find.byType(EditableText),
        'Proof\nthe studio\nmap',
      );
      await tester.pump();
      expect(words.text.split('\n'), hasLength(3));
      final editable = _editable(tester);
      final ap = PixelGrid(devicePixelRatio: dpr).devicePixels;
      final first = editable.getLocalRectForCaret(
        const TextPosition(offset: 0),
      );
      final last = editable.getLocalRectForCaret(
        TextPosition(offset: words.text.length),
      );
      final a = editable.localToGlobal(first.topLeft) * dpr;
      final b = editable.localToGlobal(last.topLeft) * dpr;
      expect(a.dx, closeTo(a.dx.roundToDouble(), 1e-3), reason: 'dpr $dpr');
      expect(b.dy, closeTo(b.dy.roundToDouble(), 1e-3), reason: 'dpr $dpr');
      // Two lines down, a whole number of art pixels.
      final down = (b.dy - a.dy) / ap;
      expect(down, closeTo(down.roundToDouble(), 1e-3), reason: 'dpr $dpr');
      expect(b.dy, greaterThan(a.dy));
    }
  });

  testWidgets('selects, copies and pastes', (tester) async {
    String? clip;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clip = (call.arguments as Map)['text'] as String?;
        } else if (call.method == 'Clipboard.getData') {
          return {'text': clip};
        } else if (call.method == 'Clipboard.hasStrings') {
          return {'value': clip != null};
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
    final words = TextEditingController(text: 'Proof the studio map');
    addTearDown(words.dispose);
    await tester.pumpWidget(
      _host(PixelTextField(controller: words, autofocus: true)),
    );
    await tester.pump();
    words.selection = const TextSelection(baseOffset: 10, extentOffset: 16);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pump();
    expect(clip, 'studio');
    words.selection = TextSelection.collapsed(offset: words.text.length);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pumpAndSettle();
    expect(words.text, 'Proof the studio mapstudio');
    // The selection is drawn as one flat colour behind the glyphs.
    words.selection = const TextSelection(baseOffset: 0, extentOffset: 5);
    await tester.pump();
    expect(_editable(tester).selectionColor, isNotNull);
    expect(_editable(tester).selectionColor!.a, 1.0);
  });

  testWidgets('keeps an input method composing range', (tester) async {
    final words = TextEditingController();
    addTearDown(words.dispose);
    await tester.pumpWidget(
      _host(PixelTextField(controller: words, autofocus: true)),
    );
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'にほ',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      ),
    );
    await tester.pump();
    expect(words.value.composing, const TextRange(start: 0, end: 2));
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '日本',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    await tester.pump();
    expect(words.text, '日本');
    expect(words.value.composing, TextRange.empty);
  });

  testWidgets('right to left: the caret starts at the end of the box', (
    tester,
  ) async {
    final words = TextEditingController(text: 'صباح الخير');
    addTearDown(words.dispose);
    await tester.pumpWidget(
      _host(
        PixelTextField(controller: words, autofocus: true),
        direction: TextDirection.rtl,
      ),
    );
    await tester.pump();
    final editable = _editable(tester);
    final start = editable.getLocalRectForCaret(const TextPosition(offset: 0));
    final end = editable.getLocalRectForCaret(
      TextPosition(offset: words.text.length),
    );
    expect(start.left, greaterThan(end.left));
    expect(start.left, greaterThan(editable.size.width / 2));
  });

  testWidgets('large type is drawn in whole blocks on the grid', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => PixelText(
            '01:42',
            style: PixelTheme.of(context).textTheme.display,
          ),
        ),
      ),
    );
    final paragraph = tester.renderObject<RenderParagraph>(find.text('01:42'));
    final origin = paragraph.localToGlobal(Offset.zero) * 3.5;
    expect(origin.dx, closeTo(origin.dx.roundToDouble(), 1e-3));
    expect(origin.dy, closeTo(origin.dy.roundToDouble(), 1e-3));
    // Set at half size, shown twice as large: one child unit is 2 device px.
    final two = paragraph.localToGlobal(const Offset(1, 0)) * 3.5 - origin;
    expect(two.dx, closeTo(2, 1e-6));
    expect(tester.layers.whereType<ImageFilterLayer>(), isNotEmpty);
  });

  testWidgets('the glyphs start on a whole device pixel at every density', (
    tester,
  ) async {
    for (final dpr in [1.0, 1.5, 2.0, 2.625, 3.0, 3.5]) {
      tester.view.devicePixelRatio = dpr;
      addTearDown(tester.view.reset);
      final words = TextEditingController(text: 'Studio map');
      addTearDown(words.dispose);
      await tester.pumpWidget(
        _host(PixelTextField(controller: words, labelText: 'Title')),
      );
      await tester.pump();
      final editable = _editable(tester);
      final origin = editable.localToGlobal(Offset.zero) * dpr;
      expect(
        origin.dx,
        closeTo(origin.dx.roundToDouble(), 1e-3),
        reason: 'x at dpr $dpr',
      );
      expect(
        origin.dy,
        closeTo(origin.dy.roundToDouble(), 1e-3),
        reason: 'y at dpr $dpr',
      );
      // One device pixel in the editable is one device pixel on screen.
      final one = editable.localToGlobal(const Offset(1, 1)) * dpr - origin;
      expect(one.dx, closeTo(1, 1e-6), reason: 'scale at dpr $dpr');
      // Its line is a whole number of device pixels tall.
      final line = editable.preferredLineHeight;
      expect(
        line,
        closeTo(line.roundToDouble(), 1e-6),
        reason: 'line at dpr $dpr',
      );
    }
  });
}
