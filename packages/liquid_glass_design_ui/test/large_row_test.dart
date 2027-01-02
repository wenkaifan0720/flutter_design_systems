import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A row with a picture at the accessibility sizes of text, as UIKit and SwiftUI lay it out on an iPhone (iOS 27.2).
void main() {
  const face = SizedBox.square(key: Key('face'), dimension: 40),
      long = 'Two entries from Thursday need your word before the report goes';

  Future<void> show(
    WidgetTester t,
    GlassListRow row, {
    double text = 33 / 17,
    TextDirection way = TextDirection.ltr,
    double width = 370,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 1400);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(text)),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: GlassListSection(
                  margin: EdgeInsets.zero,
                  children: [row],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Rect at(WidgetTester t, String words) => t.getRect(find.text(words));
  Rect picture(WidgetTester t) => t.getRect(find.byKey(const Key('face')));
  final row = GlassListRow(
    leading: face,
    title: const Text('Tally'),
    subtitle: const Text(long),
    accessory: GlassRowAccessory.chevron,
    onTap: () {},
  );

  testWidgets(
    "the picture stands on the title's line, and the rest under both from the card's inset",
    (t) async {
      await show(t, row);
      expect(
        picture(t).center.dy,
        moreOrLessEquals(at(t, 'Tally').center.dy, epsilon: .6),
      );
      expect(at(t, 'Tally').left, greaterThan(picture(t).right));
      expect(at(t, long).left, moreOrLessEquals(20, epsilon: .01));
      expect(at(t, long).top, greaterThanOrEqualTo(at(t, 'Tally').bottom));

      await show(t, row, way: TextDirection.rtl);
      expect(at(t, long).right, moreOrLessEquals(350, epsilon: .01));
      expect(picture(t).left, greaterThan(at(t, 'Tally').right));
    },
  );

  testWidgets(
    'at the other sizes it stays in the middle of the row, and the words beside it',
    (t) async {
      for (final text in [1.0, 23 / 17]) {
        await show(t, row, text: text);
        final card = t.getRect(find.byType(GlassListRow));
        expect(
          picture(t).center.dy,
          moreOrLessEquals(card.center.dy, epsilon: 1),
        );
        expect(at(t, long).left, at(t, 'Tally').left);
      }
    },
  );

  testWidgets('a title of two lines keeps the picture on its first', (t) async {
    const title = '24 pages and the map of it';
    await show(t, const GlassListRow(leading: face, title: Text(title)));
    final words = t.renderObject<RenderParagraph>(find.text(title)),
        line = words.getPositionForOffset(Offset.zero),
        high = words.getFullHeightForCaret(line);
    expect(at(t, title).height, greaterThan(high * 1.5));
    expect(
      picture(t).center.dy,
      moreOrLessEquals(at(t, title).top + high / 2, epsilon: 1.5),
    );
  });

  testWidgets('a word too long beside it goes under it, whole', (t) async {
    const title = 'Photographs';
    await show(
      t,
      const GlassListRow(
        leading: face,
        title: Text(title),
        additionalInfo: Text('12'),
      ),
      text: 35 / 17,
      width: 430,
    );
    expect(at(t, title).top, greaterThanOrEqualTo(picture(t).bottom));
    expect(at(t, title).left, moreOrLessEquals(20, epsilon: .01));
    expect(at(t, '12').left, moreOrLessEquals(20, epsilon: .01));
  });

  testWidgets(
    'a value, a badge and a control under the title start there too',
    (t) async {
      await show(
        t,
        const GlassListRow(
          leading: face,
          title: Text('Language'),
          additionalInfo: Text('English'),
        ),
      );
      expect(at(t, 'English').left, moreOrLessEquals(20, epsilon: .01));
      await show(
        t,
        GlassListRow(
          leading: face,
          title: const Text('Language'),
          badge: const Text('1234'),
          trailing: GlassButton(
            onPressed: () {},
            child: const Text('Choose one'),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(
        t.getRect(find.byType(GlassButton)).left,
        moreOrLessEquals(20, epsilon: .01),
      );
    },
  );
}
