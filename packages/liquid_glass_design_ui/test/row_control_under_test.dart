import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A wide control at the end of a row goes under the row's title where a word of the title would break in two beside it.
void main() {
  final date = GlassDatePicker(
    value: DateTime(2026, 12, 29),
    onChanged: (_) {},
    firstDate: DateTime(2026),
    lastDate: DateTime(2028),
  );
  Widget menu(ValueChanged<String> onChanged, {String? error}) =>
      GlassMenuPicker<String>(
        value: 'Large',
        options: const ['Large', 'Small'],
        onChanged: onChanged,
        semanticLabel: 'Size',
        errorText: error,
      );

  Future<void> put(
    WidgetTester t,
    Widget row, {
    required double width,
    required double scale,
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

  // Whether each word of [text] stands on one line.
  bool whole(WidgetTester t, String text) {
    final words = t.renderObject<RenderParagraph>(find.text(text));
    return words.getMinIntrinsicWidth(double.infinity) <= words.size.width;
  }

  // The control as it is drawn, without the title.
  Rect at(WidgetTester t, Widget control) =>
      t.getRect(find.byWidgetPredicate((w) => identical(w, control)));

  for (final (width, scale, size) in const [
    (360.0, 2.0, '200 %'),
    (402.0, 53 / 17, 'the largest size'),
  ]) {
    for (final way in TextDirection.values) {
      for (final (name, control) in [('date', date), ('menu', menu((_) {}))]) {
        testWidgets('a $name at $width and $size, ${way.name}', (t) async {
          await ready(t);
          await put(
            t,
            GlassListRow(title: const Text('Size'), trailing: control),
            width: width,
            scale: scale,
            way: way,
          );
          final row = t.getRect(find.byType(GlassListRow).first),
              title = t.getRect(find.text('Size')),
              it = at(t, control);
          expect(whole(t, 'Size'), isTrue);
          expect(it.center.dy, greaterThan(title.bottom));
          expect(it.bottom, lessThan(row.bottom));
          // Both begin where the row's words do, and end within them.
          if (way == TextDirection.ltr) {
            expect(it.left, row.left + 20);
            expect(title.left, row.left + 20);
          } else {
            expect(it.right, row.right - 20);
            expect(title.right, row.right - 20);
          }
          expect(it.width, lessThanOrEqualTo(row.width - 40));
          if (name == 'date') {
            // The whole day is in its capsule.
            final day = t.getRect(find.text('Dec 29, 2026'));
            expect(day.left, greaterThanOrEqualTo(it.left + 11.9));
            expect(day.right, lessThanOrEqualTo(it.right - 11.9));
          }
          expect(t.getRect(find.byType(GlassListRow).last).top, row.bottom);
        });
      }
    }
  }

  testWidgets('where both fit the control stays at the end', (t) async {
    await ready(t);
    for (final desk in const [false, true]) {
      await put(
        t,
        GlassListRow(title: const Text('Day'), trailing: date),
        width: 402,
        scale: 1,
        desk: desk,
      );
      final row = t.getRect(find.byType(GlassListRow).first), it = at(t, date);
      expect(it.right, row.right - (desk ? 12 : 20));
      expect(it.center.dy, moreOrLessEquals(row.center.dy, epsilon: .5));
    }
  });

  testWidgets('a title of several words goes on two lines beside it', (
    t,
  ) async {
    await ready(t);
    await put(
      t,
      GlassListRow(title: const Text('A b c d e'), trailing: date),
      width: 402,
      scale: 1,
    );
    expect(
      at(t, date).right,
      t.getRect(find.byType(GlassListRow).first).right - 20,
    );
  });

  testWidgets('a switch stays at the end at every size', (t) async {
    await ready(t);
    final control = GlassSwitch(value: true, onChanged: (_) {});
    await put(
      t,
      GlassListRow(title: const Text('Notifications'), trailing: control),
      width: 360,
      scale: 53 / 17,
    );
    final row = t.getRect(find.byType(GlassListRow).first);
    expect(at(t, control).center.dx, greaterThan(row.center.dx));
    expect(
      at(t, control).center.dy,
      moreOrLessEquals(row.center.dy, epsilon: .5),
    );
  });

  testWidgets('a Japanese title is not set one letter under the other', (
    t,
  ) async {
    await ready(t);
    await put(
      t,
      GlassListRow(title: const Text('開始日'), trailing: date),
      width: 360,
      scale: 2,
    );
    expect(
      at(t, date).center.dy,
      greaterThan(t.getRect(find.text('開始日')).bottom),
    );
  });

  testWidgets(
    'what is wrong with it begins where it does, and it stays the same one',
    (t) async {
      await ready(t);
      final end = find.byType(GlassMenuPicker<String>);
      Future<void> show(String? error, double scale) => put(
        t,
        GlassListRow(
          title: const Text('Size'),
          trailing: menu((_) {}, error: error),
        ),
        width: 360,
        scale: scale,
      );
      await show(null, 1);
      final one = t.element(end);
      await show(null, 2);
      expect(t.element(end), same(one));
      final alone = t.getRect(find.byType(GlassListRow).first),
          control = t.getRect(end);
      await show('Wrong', 2);
      final words = find.text('Wrong');
      expect(t.element(end), same(one));
      expect(t.getRect(end), control);
      expect(t.getRect(words).top, alone.bottom);
      expect(t.renderObject<RenderParagraph>(words).textAlign, TextAlign.start);
      expect(t.getRect(words).left, control.left);
      await show('Wrong', 1);
      expect(t.renderObject<RenderParagraph>(words).textAlign, TextAlign.end);
    },
  );

  testWidgets('under the title it is pressed as before', (t) async {
    await ready(t);
    String? chosen;
    await put(
      t,
      GlassListRow(
        title: const Text('Size'),
        trailing: menu((next) => chosen = next),
      ),
      width: 360,
      scale: 2,
    );
    await t.tap(find.text('Large'));
    await t.pumpAndSettle();
    await t.tap(find.text('Small').last);
    await t.pumpAndSettle();
    expect(chosen, 'Small');
  });

  testWidgets('a row says beforehand how high it will be', (t) async {
    await ready(t);
    for (final scale in const [1.0, 2.0]) {
      await put(
        t,
        GlassListRow(title: const Text('Size'), trailing: date),
        width: 360,
        scale: scale,
      );
      final row = t.renderObject<RenderBox>(find.byType(GlassListRow).first);
      expect(
        row.getMaxIntrinsicHeight(row.size.width),
        moreOrLessEquals(row.size.height, epsilon: .5),
      );
      expect(
        row.getDryLayout(BoxConstraints.tightFor(width: row.size.width)),
        row.size,
      );
    }
  });
}
