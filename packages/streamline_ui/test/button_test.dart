import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  setUpAll(streamlineLoadFonts);

  testWidgets('a key asks for the width its whole legend needs', (
    tester,
  ) async {
    const key = Key('switch');
    await tester.pumpWidget(
      StreamlineApp(
        home: Center(
          child: StreamlineButton(
            key: key,
            icon: const StreamlineIcon(StreamlineIcons.repeat),
            onPressed: () {},
            child: const Text('Switch task'),
          ),
        ),
      ),
    );
    final box = tester.renderObject<RenderBox>(find.byKey(key));
    final asked = box.getMaxIntrinsicWidth(double.infinity);
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('SWITCH TASK'),
        matching: find.byType(RichText),
      ),
    );
    final legend = text.getMaxIntrinsicWidth(double.infinity);
    // 22 a side, the icon and its gap.
    expect(asked, greaterThanOrEqualTo(legend + 44 + 18 + 8 - 0.01));
    expect(box.size.width, moreOrLessEquals(asked, epsilon: 0.5));
    expect(text.didExceedMaxLines, isFalse);
  });

  for (final (name, key) in [
    (
      'a key',
      StreamlineButton(onPressed: () {}, child: const Text('Fill in the form')),
    ),
    (
      'a small key',
      StreamlineButton.chrome(
        small: true,
        onPressed: () {},
        child: const Text('Fill in the form'),
      ),
    ),
    (
      'a floating key',
      StreamlineFloatingActionButton(
        icon: const StreamlineIcon(StreamlineIcons.plus),
        label: const Text('Fill in the form'),
        onPressed: () {},
      ),
    ),
    (
      'a split key',
      StreamlineSplitButton(
        label: 'Fill in the form',
        onPressed: () {},
        actions: [StreamlineSplitAction(label: 'Print it', onPressed: () {})],
      ),
    ),
    (
      'a key of a group',
      StreamlineButtonGroup(
        items: [
          StreamlineButtonGroupItem(label: 'Copy', onPressed: () {}),
          StreamlineButtonGroupItem(
            label: 'Fill in the form',
            onPressed: () {},
          ),
        ],
      ),
    ),
  ]) {
    testWidgets('$name stands on two lines before it cuts a letter', (
      tester,
    ) async {
      Future<(RenderParagraph, double)> at(double width, double scale) async {
        await tester.pumpWidget(
          StreamlineApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Center(
              child: SizedBox(
                width: width,
                child: Center(child: key),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        return (
          tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text('FILL IN THE FORM'),
              matching: find.byType(RichText),
            ),
          ),
          tester.getSize(find.byWidget(key)).height,
        );
      }

      final (one, short) = await at(600, 1);
      expect(one.didExceedMaxLines, isFalse);
      final line = one.size.height;
      // Narrow enough that the legend wraps once the key's ends have
      // narrowed as far as they go (to 8 a side from 16 on a small key, to
      // 10 from 22 on the others).
      final (two, tall) = await at(switch (name) {
        'a small key' => 214,
        'a key of a group' => 416,
        _ => 266,
      }, 2);
      expect(two.didExceedMaxLines, isFalse);
      expect(two.size.height, moreOrLessEquals(line * 4, epsilon: 3));
      // It grows for them, and they keep clear of its edges.
      expect(tall, greaterThan(short));
      expect(tall, greaterThanOrEqualTo(two.size.height + 10));
    });
  }

  testWidgets('two lines of a legend are near as long, over the horizon', (
    tester,
  ) async {
    for (final (words, reach) in [
      ('Fill in the form now', 0.885),
      ('املأ نموذج الجمارك', 1.0),
    ]) {
      final key = StreamlineButton.chrome(onPressed: () {}, child: Text(words));
      await tester.pumpWidget(
        StreamlineApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Center(
            child: SizedBox(width: 230, child: Center(child: key)),
          ),
        ),
      );
      final legend = find.descendant(
        of: find.byWidget(key),
        matching: find.byType(RichText),
      );
      final p = tester.renderObject<RenderParagraph>(legend);
      expect(p.didExceedMaxLines, isFalse);
      final lines = p.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: words.length),
      );
      final rows = <double, double>{};
      for (final l in lines) {
        rows[l.top.roundToDouble()] =
            (rows[l.top.roundToDouble()] ?? 0) + l.right - l.left;
      }
      expect(rows, hasLength(2));
      final (a, b) = (rows.values.first, rows.values.last);
      expect((a - b).abs() / (a > b ? a : b), lessThan(0.5));
      // The plate goes dark from 0.68 of its height.
      final (box, text) = (
        tester.getRect(find.byWidget(key)),
        tester.getRect(legend),
      );
      expect(
        text.top + text.height * reach,
        lessThanOrEqualTo(box.top + box.height * 0.7),
      );
    }
  });

  testWidgets('keys short of room even for two lines print smaller, alike', (
    tester,
  ) async {
    await tester.pumpWidget(
      StreamlineApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Center(
          child: SizedBox(
            width: 285,
            child: StreamlineButtonGroup(
              items: [
                StreamlineButtonGroupItem(label: 'Copy', onPressed: () {}),
                StreamlineButtonGroupItem(
                  label: 'Fill in the form',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    RenderParagraph words(String s) => tester.renderObject(
      find.descendant(of: find.text(s), matching: find.byType(RichText)),
    );
    final long = words('FILL IN THE FORM');
    expect(long.didExceedMaxLines, isFalse);
    expect(words('COPY').text.style!.fontSize, long.text.style!.fontSize);
    // Still larger than at normal text.
    expect(long.text.style!.fontSize! * 2, greaterThan(13.5));
  });

  testWidgets('a word wider than its key is set smaller, not broken', (
    tester,
  ) async {
    const word = 'DAMPFSCHIFFFAHRT';
    final group = StreamlineButtonGroup(
      items: [
        StreamlineButtonGroupItem(label: 'Aisle', onPressed: () {}),
        StreamlineButtonGroupItem(label: word, onPressed: () {}),
      ],
    );
    final key = StreamlineButton(onPressed: () {}, child: const Text(word));
    for (final w in [key, group]) {
      await tester.pumpWidget(
        StreamlineApp(
          home: Center(
            child: SizedBox(
              width: w == group ? 320 : 180,
              child: Center(child: w),
            ),
          ),
        ),
      );
      RenderParagraph words(String s) => tester.renderObject(
        find.descendant(of: find.text(s), matching: find.byType(RichText)),
      );
      final p = words(word);
      expect(
        p.size.width,
        greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity) - 0.01),
      );
      expect(p.size.height, lessThan(24));
      expect(
        p.getTransformTo(null).getMaxScaleOnAxis() * p.text.style!.fontSize!,
        greaterThanOrEqualTo(9.99),
      );
      // It stays inside its key, and the keys of a group print alike.
      final drawn = MatrixUtils.transformRect(
        p.getTransformTo(null),
        Offset.zero & p.size,
      );
      final box = tester.getRect(find.byWidget(w));
      expect(drawn.left, greaterThan(box.left + 8));
      expect(drawn.right, lessThan(box.right - 8));
      if (w == group) {
        expect(words('AISLE').text.style!.fontSize, p.text.style!.fontSize);
      }
    }
  });

  testWidgets('a key given a fraction of a pixel short keeps its legend', (
    tester,
  ) async {
    const key = Key('switch');
    Widget button() => StreamlineButton(
      key: key,
      icon: const StreamlineIcon(StreamlineIcons.repeat),
      onPressed: () {},
      child: const Text('Switch task'),
    );
    await tester.pumpWidget(StreamlineApp(home: Center(child: button())));
    final asked = tester
        .renderObject<RenderBox>(find.byKey(key))
        .getMaxIntrinsicWidth(double.infinity);
    await tester.pumpWidget(
      StreamlineApp(
        home: Center(
          child: SizedBox(width: asked - 0.5, child: button()),
        ),
      ),
    );
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('SWITCH TASK'),
        matching: find.byType(RichText),
      ),
    );
    expect(
      text.size.width,
      greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity) - 0.01),
    );
  });
}
