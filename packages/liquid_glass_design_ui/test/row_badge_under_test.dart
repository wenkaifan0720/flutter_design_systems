import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The badge of a row goes under the row's title where a word of the title would break in two beside it.
void main() {
  Future<void> put(
    WidgetTester t,
    Widget row, {
    double width = 360,
    double scale = 2,
    TextDirection way = TextDirection.ltr,
    bool desk = false,
  }) async {
    final list = GlassListSection(
      children: [
        row,
        const GlassListRow(title: Text('Next')),
      ],
    );
    await t.pumpWidget(
      stage(
        Directionality(
          textDirection: way,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Overlay.wrap(
                child: SingleChildScrollView(
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: desk ? GlassSizes.desktop(child: list) : list,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  bool whole(WidgetTester t, String text) {
    final words = t.renderObject<RenderParagraph>(find.text(text));
    return words.getMinIntrinsicWidth(double.infinity) <= words.size.width;
  }

  Rect row(WidgetTester t) => t.getRect(find.byType(GlassListRow).first);
  Rect words(WidgetTester t, String text) => t.getRect(find.text(text));

  const title = 'Barrow', badge = 'Lent out', long = 'Lent out since May';

  for (final (width, scale, size) in const [
    (360.0, 2.0, '200 %'),
    (402.0, 53 / 17, 'the largest size'),
  ]) {
    for (final way in TextDirection.values) {
      testWidgets('it goes under the title: $width, $size, ${way.name}', (
        t,
      ) async {
        await ready(t);
        await put(
          t,
          const GlassListRow(title: Text(title), badge: Text(badge)),
          width: width,
          scale: scale,
          way: way,
        );
        final all = row(t), name = words(t, title), it = words(t, badge);
        expect(whole(t, title), isTrue);
        expect(it.top, greaterThanOrEqualTo(name.bottom));
        expect(it.top, lessThan(name.bottom + 8));
        if (way == TextDirection.ltr) {
          expect(name.left, all.left + 20);
          expect(it.left, all.left + 20);
        } else {
          expect(name.right, all.right - 20);
          expect(it.right, all.right - 20);
        }
        expect(all.bottom - it.bottom, greaterThan(8));
        expect(t.getRect(find.byType(GlassListRow).last).top, all.bottom);
      });
    }
  }

  testWidgets('it stands where the value of a row stands', (t) async {
    await ready(t);
    await put(
      t,
      const GlassListRow(title: Text(title), additionalInfo: Text(badge)),
    );
    final value = words(t, badge).topLeft - row(t).topLeft,
        high = row(t).height;
    await put(t, const GlassListRow(title: Text(title), badge: Text(badge)));
    final it = words(t, badge).topLeft - row(t).topLeft;
    expect(it.dx, moreOrLessEquals(value.dx, epsilon: .5));
    expect(it.dy, moreOrLessEquals(value.dy, epsilon: .5));
    expect(row(t).height, moreOrLessEquals(high, epsilon: .5));
  });

  testWidgets('where both fit it stays at the end', (t) async {
    await ready(t);
    for (final (scale, text, desk) in const [
      (1.0, badge, false),
      (1.0, badge, true),
      (2.0, '12', false),
    ]) {
      await put(
        t,
        GlassListRow(title: const Text('Barrow'), badge: Text(text)),
        scale: scale,
        desk: desk,
      );
      expect(words(t, text).right, row(t).right - (desk ? 12 : 20));
      expect(
        words(t, text).center.dy,
        moreOrLessEquals(row(t).center.dy, epsilon: 1),
      );
    }
  });

  testWidgets('a title of several words goes on two lines beside it', (
    t,
  ) async {
    await ready(t);
    await put(
      t,
      const GlassListRow(
        title: Text('A b c d e f g h i j k l m'),
        badge: Text(badge),
      ),
      scale: 1,
    );
    expect(words(t, badge).right, row(t).right - 20);
  });

  testWidgets('a switch stays at the end, the badge under the title', (
    t,
  ) async {
    await ready(t);
    final control = GlassSwitch(value: true, onChanged: (_) {});
    await put(
      t,
      GlassListRow(
        title: const Text('Barrow'),
        badge: const Text(badge),
        trailing: control,
      ),
    );
    final at = t.getRect(find.byType(GlassSwitch));
    expect(whole(t, 'Barrow'), isTrue);
    expect(
      words(t, badge).top,
      greaterThanOrEqualTo(words(t, 'Barrow').bottom),
    );
    expect(at.center.dx, greaterThan(row(t).center.dx));
    expect(at.center.dy, moreOrLessEquals(row(t).center.dy, epsilon: .5));
  });

  testWidgets('a wide control goes under both', (t) async {
    await ready(t);
    await put(
      t,
      GlassListRow(
        title: const Text(title),
        badge: const Text(badge),
        trailing: GlassMenuPicker<String>(
          value: 'Large',
          options: const ['Large', 'Small'],
          onChanged: (_) {},
          semanticLabel: 'Size',
        ),
      ),
    );
    final picker = t.getRect(find.byType(GlassMenuPicker<String>));
    expect(whole(t, title), isTrue);
    expect(words(t, badge).top, greaterThanOrEqualTo(words(t, title).bottom));
    expect(words(t, 'Large').top, greaterThan(words(t, badge).bottom));
    expect(picker.bottom, lessThan(row(t).bottom));
  });

  testWidgets('a long one goes on over two lines within the row', (t) async {
    await ready(t);
    await put(
      t,
      const GlassListRow(title: Text(title), badge: Text(long)),
      scale: 53 / 17,
    );
    expect(words(t, long).left, row(t).left + 20);
    expect(words(t, long).right, lessThanOrEqualTo(row(t).right - 20));
  });

  testWidgets('a row says beforehand how high it will be', (t) async {
    await ready(t);
    for (final scale in const [1.0, 2.0]) {
      await put(
        t,
        const GlassListRow(title: Text(title), badge: Text(badge)),
        scale: scale,
      );
      final box = t.renderObject<RenderBox>(find.byType(GlassListRow).first);
      expect(
        box.getMaxIntrinsicHeight(box.size.width),
        moreOrLessEquals(box.size.height, epsilon: .5),
      );
      expect(
        box.getDryLayout(BoxConstraints.tightFor(width: box.size.width)),
        box.size,
      );
    }
  });
}
