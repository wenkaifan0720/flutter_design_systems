// A value of a style that a component says it uses is seen, and a note that is
// shown is heard.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

const _window = Size(390, 600);
const _ink = Color(0xFF2C5C8C), _other = Color(0xFFB0306A);

Future<ByteData> _picture(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & _window);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
}

/// How many points of the window are [colour].
Future<int> _count(WidgetTester tester, Color colour) async {
  final picture = await _picture(tester);
  var count = 0;
  for (var i = 0; i < picture.lengthInBytes; i += 4) {
    if (_colour(picture, i) == colour) count++;
  }
  return count;
}

Color _colour(ByteData picture, int i) => Color.fromARGB(
  picture.getUint8(i + 3),
  picture.getUint8(i),
  picture.getUint8(i + 1),
  picture.getUint8(i + 2),
);

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  ComicComponentThemes components = const ComicComponentThemes(),
  Size size = _window,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ComicApp(
      debugShowCheckedModeBanner: false,
      brightness: Brightness.light,
      theme: ComicThemeData(components: components),
      home: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

ComicStyle _text(double spacing) => ComicStyle(
  textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: spacing)),
);

void main() {
  testWidgets('the border of an action sheet goes before the theme\'s, round a '
      'disabled action too', (tester) async {
    ComicStyle border(Color color) => ComicStyle(
      side: WidgetStatePropertyAll(BorderSide(color: color, width: 3)),
    );
    await _show(
      tester,
      ComicActionSheet<int>(
        actions: const [ComicSheetAction('Rename', value: 0, enabled: false)],
        onSelected: (_) {},
        style: border(_ink),
      ),
      components: ComicComponentThemes(sheetStyle: border(_other)),
    );
    expect(await _count(tester, _ink), greaterThan(500));
    expect(await _count(tester, _other), 0);
  });

  testWidgets('the list of mentions has the corners of its style', (
    tester,
  ) async {
    Future<ComicBalloonBorder> balloon(ComicStyle? style) async {
      final text = RawMentionsController();
      addTearDown(text.dispose);
      await _show(
        tester,
        ComicMentions(
          triggers: const [
            RawMentionTrigger('@', options: [RawMentionOption('Pat')]),
          ],
          style: style,
          child: ComicTextField(labelText: 'Comment', controller: text),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Hello @');
      await tester.pumpAndSettle();
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .where((painter) => '${painter.runtimeType}' == '_BalloonPainter');
      final shape = (painters.single as dynamic).shape as ComicBalloonBorder;
      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      return shape;
    }

    final usual = await balloon(null);
    expect((usual.form, usual.radius), (ComicBalloonForm.rounded, 16));
    final own = await balloon(
      const ComicStyle(
        borderRadius: WidgetStatePropertyAll(
          BorderRadius.all(Radius.circular(4)),
        ),
      ),
    );
    expect((own.radius, own.tail, own.side), (4, usual.tail, usual.side));
    final cloud = await balloon(
      const ComicStyle(
        shape: WidgetStatePropertyAll(
          ComicBalloonBorder(form: ComicBalloonForm.cloud, radius: 30),
        ),
      ),
    );
    expect((cloud.form, cloud.radius), (ComicBalloonForm.cloud, 30));
    expect((cloud.tail, cloud.side), (usual.tail, usual.side));
  });

  testWidgets('a thought is in capital letters with a style too', (
    tester,
  ) async {
    for (final style in [null, _text(3)]) {
      await _show(
        tester,
        ComicThought(const Text('Who has the tent?'), style: style),
      );
      expect(find.text('WHO HAS THE TENT?'), findsOneWidget);
    }
  });

  testWidgets('a destructive outlined button has the theme\'s style of '
      'outlined buttons', (tester) async {
    await _show(
      tester,
      const ComicButton(
        onPressed: _none,
        isDestructiveAction: true,
        child: Text('Delete'),
      ),
      components: const ComicComponentThemes(
        buttonStyle: ComicStyle(backgroundColor: WidgetStatePropertyAll(_ink)),
        filledButtonStyle: ComicStyle(
          backgroundColor: WidgetStatePropertyAll(_other),
        ),
      ),
    );
    expect(await _count(tester, _ink), greaterThan(500));
  });

  testWidgets('a screen reader reads the note of a radio button', (
    tester,
  ) async {
    await _show(
      tester,
      ComicRadioGroup<int>(
        labelText: 'Edition',
        options: const [
          ComicRadio(0, 'Print', note: 'Posted each month'),
          ComicRadio(1, 'Web', noteWidget: Text('Read at once')),
          ComicRadio(2, 'Both'),
        ],
        groupValue: 0,
        onChanged: (_) {},
      ),
    );
    expect(_hintOf('Print'), 'Posted each month');
    expect(_hintOf('Web'), 'Read at once');
    expect(_hintOf('Both'), '');
  });

  for (final width in [390.0, 900.0]) {
    testWidgets('a screen reader reads the note of a choice, $width wide', (
      tester,
    ) async {
      await _show(
        tester,
        ComicChoices(
          options: const [
            ComicChoice('Mild', note: 'No chilli'),
            ComicChoice('Hot', noteWidget: Text('Two chillies')),
          ],
          value: 'Mild',
          onChanged: (_) {},
        ),
        size: Size(width, 600),
      );
      expect(_hintOf('Mild'), 'No chilli');
      expect(_hintOf('Hot'), 'Two chillies');
    });
  }
}

String _hintOf(String label) =>
    find.semantics.byLabel(label).evaluate().single.getSemanticsData().hint;

void _none() {}
