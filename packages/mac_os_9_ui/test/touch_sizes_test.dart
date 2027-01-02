import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

import 'app.dart';

void main() {
  useWholePixels();

  // The typeface and the size of each style, in pixels.
  Map<String, (String?, double)> read(WidgetTester tester) {
    final words = MacOs9Theme.of(tester.element(find.byKey(const Key('here'))))
        .textTheme;
    (String?, double) of(TextStyle style) =>
        (style.fontFamily?.split('/').last, style.fontSize!);
    return {
      'body': of(words.body),
      'heading': of(words.heading),
      'display': of(words.display),
      'list': of(words.list),
      'caption': of(words.caption),
    };
  }

  Widget here([double scale = 1]) =>
      app(const SizedBox(key: Key('here')), textScale: scale);

  testWidgets('with a mouse there are two sizes', (tester) async {
    await tester.pumpWidget(here());
    expect(read(tester), {
      'body': ('MacOs9 Sans', 12),
      'heading': ('MacOs9 Sans', 12),
      'display': ('MacOs9 Sans', 12),
      'list': ('MacOs9 Sans Small', 10),
      'caption': ('MacOs9 Sans Small', 10),
    });
  }, variant: desktop);

  testWidgets('with a finger each has letters drawn for it', (tester) async {
    await tester.pumpWidget(here());
    expect(read(tester), {
      'body': ('MacOs9 Sans 14', 14),
      'heading': ('MacOs9 Sans 18', 18),
      'display': ('MacOs9 Sans 34', 34),
      'list': ('MacOs9 Sans Small 13', 13),
      'caption': ('MacOs9 Sans Small 12', 12),
    });
  }, variant: phone);

  testWidgets('and grow in small steps with the text size', (tester) async {
    final sizes = <double>[];
    for (final scale in const [0.8, 1.0, 1.3, 1.7, 2.0, 3.0]) {
      await tester.pumpWidget(here(scale));
      sizes.add(read(tester)['body']!.$2);
    }
    expect(sizes, [12, 14, 18, 24, 28, 42]);
  }, variant: phone);

  testWidgets('a box and a round button are larger for a finger', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Column(
          children: [
            MacOs9Checkbox(
              value: true,
              semanticLabel: 'Box',
              onChanged: (_) {},
            ),
            MacOs9Radio<int>(
              value: 1,
              groupValue: 1,
              semanticLabel: 'Round',
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    Size drawn(Type part) => tester.getSize(
      find
          .descendant(of: find.byType(part), matching: find.byType(MacOs9Paint))
          .first,
    );
    expect(tester.getSize(find.byType(MacOs9Checkbox)), const Size(40, 40));
    expect(drawn(MacOs9Checkbox).height, 17);
    expect(drawn(MacOs9Radio<int>).height, 16);
  }, variant: phone);

  testWidgets('two accents that look alike are two drawings', (tester) async {
    for (final style in [
      MacOs9TextTheme.standard().body,
      MacOs9TextTheme.standard().list,
    ]) {
      await tester.pumpWidget(
        app(
          Row(
            children: [
              for (final letter in const ['õ', 'ő'])
                RepaintBoundary(
                  key: Key(letter),
                  child: Text(letter, style: style),
                ),
            ],
          ),
        ),
      );
      final pictures = <List<int>>[];
      for (final letter in const ['õ', 'ő']) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(Key(letter)),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = (await image.toByteData())!;
          pictures.add(data.buffer.asUint8List());
          image.dispose();
        });
      }
      expect(pictures.first, isNot(pictures.last));
    }
  }, variant: desktop);
}
