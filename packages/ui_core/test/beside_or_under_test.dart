// RawBesideOrUnder: a row's words and what the row ends in. The end stands
// beside the words while their longest word keeps its room, else under them,
// whole, and nothing runs off the row.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _mail = 'alexandra.montgomery@northwind-traders.com';

// In the test font a letter is as wide as the type is large: 10 here.
const _type = TextStyle(fontSize: 10, height: 1);

void main() {
  final layout = find.byType(RawBesideOrUnder);
  final title = find.byKey(const ValueKey('title'));
  final end = find.byKey(const ValueKey('end'));

  Widget row({
    String words = 'Email',
    Widget? end,
    String value = _mail,
    double spacing = 12,
    double underSpacing = 2,
  }) => RawBesideOrUnder(
    spacing: spacing,
    underSpacing: underSpacing,
    end: end ?? Text(value, key: const ValueKey('end')),
    child: Text(words, key: const ValueKey('title')),
  );

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double? width = 300,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: direction,
        child: DefaultTextStyle(
          style: _type,
          child: Align(
            alignment: Alignment.topLeft,
            child: width == null
                ? UnconstrainedBox(alignment: Alignment.topLeft, child: child)
                : SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );

  int lines(WidgetTester tester, Finder text) =>
      tester.getSize(text).height ~/ 10;

  for (final direction in TextDirection.values) {
    final ltr = direction == TextDirection.ltr;
    // A box [width] wide, [start] from the row's start.
    Rect at(double start, double top, double width, double height) =>
        Rect.fromLTWH(ltr ? start : 300 - start - width, top, width, height);

    group('In ${direction.name}', () {
      testWidgets('an end with room stands beside the words, on their middle', (
        tester,
      ) async {
        await show(
          tester,
          row(end: const SizedBox(key: ValueKey('end'), width: 52, height: 32)),
          direction: direction,
        );
        expect(tester.getSize(layout), const Size(300, 32));
        expect(tester.getRect(end), at(248, 0, 52, 32));
        // The words have the rest of the width.
        expect(tester.getRect(title), at(0, 11, 236, 10));
      });

      testWidgets('an end with no room stands under them, whole', (
        tester,
      ) async {
        await show(tester, row(), direction: direction);
        expect(lines(tester, title), 1);
        expect(tester.getRect(title), at(0, 0, 300, 10));
        final value = tester.getRect(end);
        expect(value.top, 12);
        expect(value.width, lessThanOrEqualTo(300));
        expect(ltr ? value.left : value.right, ltr ? 0 : 300);
        // 42 letters of 10 in 300.
        expect(lines(tester, end), 2);
        expect(tester.getSize(layout), Size(300, 12 + value.height));
      });
    });
  }

  testWidgets('the words wrap beside the end between their words', (
    tester,
  ) async {
    // 'spending' is 80 wide: with 12 and an end of 60 it needs 152.
    await show(
      tester,
      row(words: 'Monthly spending limit', value: r'$2,000'),
      width: 152,
    );
    expect(lines(tester, title), 3);
    expect(tester.getRect(end), const Rect.fromLTWH(92, 10, 60, 10));

    await show(
      tester,
      row(words: 'Monthly spending limit', value: r'$2,000'),
      width: 151,
    );
    expect(lines(tester, title), 2);
    expect(tester.getRect(end), const Rect.fromLTWH(0, 22, 60, 10));
  });

  testWidgets('a value beside the words goes under them at 200% text', (
    tester,
  ) async {
    final currency = row(words: 'Currency', value: 'US dollar');
    await show(tester, currency);
    expect(tester.getRect(end), const Rect.fromLTWH(210, 0, 90, 10));

    await show(tester, currency, scale: 2);
    // 160 and 180 have no room beside each other in 300.
    expect(tester.getRect(title), const Rect.fromLTWH(0, 0, 300, 20));
    expect(tester.getRect(end), const Rect.fromLTWH(0, 22, 180, 20));
  });

  testWidgets('an end wider than the row is held to it', (tester) async {
    await show(
      tester,
      row(end: const SizedBox(key: ValueKey('end'), width: 400, height: 32)),
    );
    expect(tester.getRect(end), const Rect.fromLTWH(0, 12, 300, 32));
  });

  testWidgets('an end that may fill takes the whole row under the words', (
    tester,
  ) async {
    Widget units(Widget end) => RawBesideOrUnder(
      spacing: 12,
      underSpacing: 2,
      endMayFill: true,
      end: end,
      child: const Text('Units'),
    );
    const half = Expanded(child: SizedBox(height: 32));
    await show(
      tester,
      units(const Row(key: ValueKey('end'), children: [half, half])),
    );
    expect(tester.getRect(end), const Rect.fromLTWH(0, 12, 300, 32));

    await show(
      tester,
      units(const SizedBox(key: ValueKey('end'), width: 52, height: 32)),
    );
    expect(tester.getRect(end), const Rect.fromLTWH(248, 0, 52, 32));
  });

  testWidgets('the two have their space round them only one under the other', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      final ltr = direction == TextDirection.ltr;
      Widget padded(double width) => IntrinsicHeight(
        child: RawBesideOrUnder(
          spacing: 12,
          underSpacing: 2,
          underPadding: const EdgeInsetsDirectional.fromSTEB(6, 4, 0, 8),
          end: SizedBox(key: const ValueKey('end'), width: width, height: 10),
          child: const Text('Email', key: ValueKey('title')),
        ),
      );
      await show(tester, padded(200), direction: direction);
      expect(tester.getSize(layout), const Size(300, 10));
      await show(tester, padded(260), direction: direction);
      expect(tester.getSize(layout), const Size(300, 34));
      expect(tester.getRect(title), Rect.fromLTWH(ltr ? 6 : 0, 4, 294, 10));
      expect(tester.getRect(end), Rect.fromLTWH(ltr ? 6 : 34, 16, 260, 10));
    }
  });

  testWidgets('words under the title send down a wide end, not a small one', (
    tester,
  ) async {
    Widget lines(double width) => RawBesideOrUnder(
      spacing: 12,
      end: SizedBox(key: const ValueKey('end'), width: width, height: 10),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Email', key: ValueKey('title')),
          Text('alexandra.montgomery@x.com'),
        ],
      ),
    );
    // The address is 260 wide: a switch of 52 breaks it, and stays.
    await show(tester, lines(52));
    expect(tester.getRect(end).left, 248);
    await show(tester, lines(151));
    expect(tester.getRect(end).topLeft, const Offset(0, 20));
  });

  testWidgets('a word longer than the row sends down a wide end, not a small '
      'one', (tester) async {
    // 'Notifications' is 130 wide.
    Widget setting(double width) => row(
      words: 'Notifications',
      end: SizedBox(key: const ValueKey('end'), width: width, height: 10),
    );
    await show(tester, setting(24), width: 120);
    expect(tester.getRect(end).left, 96);
    await show(tester, setting(61), width: 120);
    expect(tester.getRect(end).left, 0);
    // The row holds the word whole, though not beside the small end.
    await show(tester, setting(24), width: 160);
    expect(tester.getRect(end).left, 0);
  });

  testWidgets('words built from their room keep the end beside them', (
    tester,
  ) async {
    await show(
      tester,
      RawBesideOrUnder(
        end: const SizedBox(key: ValueKey('end'), width: 250, height: 10),
        child: LayoutBuilder(
          builder: (context, box) =>
              const Text('Email', key: ValueKey('title')),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(end).left, 50);
    expect(tester.getSize(title).width, 50);
  });

  testWidgets('a render object of its own asks for the room', (tester) async {
    await show(tester, const Text('Monthly limit', key: ValueKey('title')));
    final words = tester.renderObject<RenderBox>(title);
    // 'Monthly' is 70 wide.
    bool room(double end) => RawBesideOrUnder.hasRoomBeside(
      words,
      width: 200,
      end: end,
      spacing: 10,
    );
    expect(room(120), isTrue);
    expect(room(121), isFalse);
  });

  testWidgets('it lays itself out again as its parts change', (tester) async {
    await show(tester, row(value: 'Off'));
    expect(tester.getRect(end), const Rect.fromLTWH(270, 0, 30, 10));
    await show(tester, row());
    expect(tester.getTopLeft(end), const Offset(0, 12));
    await show(tester, row(underSpacing: 6));
    expect(tester.getTopLeft(end), const Offset(0, 16));
    await show(tester, row(value: 'Off'), direction: TextDirection.rtl);
    expect(tester.getTopLeft(end), Offset.zero);
    // 'Email', 'Off' and the space between fill the row to the pixel.
    await show(tester, row(value: 'Off', spacing: 220));
    expect(tester.getRect(end), const Rect.fromLTWH(270, 0, 30, 10));
    await show(tester, row(value: 'Off', spacing: 221));
    expect(tester.getTopLeft(end), const Offset(0, 12));
  });

  testWidgets('with no end the words have the whole width', (tester) async {
    await show(
      tester,
      const RawBesideOrUnder(
        spacing: 12,
        child: Text('Email', key: ValueKey('title')),
      ),
    );
    expect(tester.getRect(title), const Rect.fromLTWH(0, 0, 300, 10));
    expect(tester.getSize(layout), const Size(300, 10));
  });

  testWidgets('with no limit to its width it is as wide as the two', (
    tester,
  ) async {
    await show(tester, row(value: 'Off'), width: null);
    expect(tester.getSize(layout), const Size(92, 10));
    expect(tester.getRect(end), const Rect.fromLTWH(62, 0, 30, 10));
  });

  testWidgets('its intrinsic sizes and dry layout are the ones it lays out', (
    tester,
  ) async {
    for (final value in ['Off', _mail]) {
      for (final width in [100.0, 151.0, 300.0, 700.0]) {
        await show(tester, row(value: value), width: width);
        final box = tester.renderObject<RenderBox>(layout);
        final reason = '$value in $width';
        expect(
          box.getMinIntrinsicHeight(width),
          box.size.height,
          reason: reason,
        );
        expect(
          box.getMaxIntrinsicHeight(width),
          box.size.height,
          reason: reason,
        );
        expect(
          box.getDryLayout(BoxConstraints.tightFor(width: width)),
          box.size,
          reason: reason,
        );
      }
    }
    final box = tester.renderObject<RenderBox>(layout);
    expect(box.getMaxIntrinsicWidth(double.infinity), 50 + 12 + 420);
    expect(
      box.getMinIntrinsicWidth(double.infinity),
      tester.renderObject<RenderBox>(end).getMinIntrinsicWidth(double.infinity),
    );
  });

  testWidgets("its words stand on a row's baseline", (tester) async {
    for (final value in ['Off', _mail]) {
      await show(
        tester,
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            const Text('1', key: ValueKey('number')),
            Expanded(child: row(value: value)),
          ],
        ),
      );
      expect(
        tester.getTopLeft(title).dy,
        tester.getTopLeft(find.byKey(const ValueKey('number'))).dy,
        reason: value,
      );
    }
  });

  group('Text cut to one line', () {
    Widget cut(String text, {Key? key}) =>
        Text(text, key: key, maxLines: 1, overflow: TextOverflow.ellipsis);

    testWidgets('as a title keeps the end beside it down to its longest word', (
      tester,
    ) async {
      final limit = RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: const Text(r'$2,000', key: ValueKey('end')),
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Row(
            children: [
              const SizedBox(width: 20),
              Expanded(
                child: cut(
                  'Monthly spending limit',
                  key: const ValueKey('title'),
                ),
              ),
            ],
          ),
        ),
      );
      // 10 and 20 before it, 80 of 'spending', 12, and an end of 60.
      await show(tester, limit, width: 182);
      expect(tester.getRect(end), const Rect.fromLTWH(122, 0, 60, 10));
      expect(tester.getSize(title).width, 80);
      await show(tester, limit, width: 181);
      expect(tester.getRect(end), const Rect.fromLTWH(0, 12, 60, 10));
    });

    testWidgets('under a title gives way to the end', (tester) async {
      Widget account(Widget line) => RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: const SizedBox(key: ValueKey('end'), width: 80, height: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [const Text('Email'), line],
        ),
      );
      await show(tester, account(cut(_mail)), width: 150);
      expect(tester.getRect(end), const Rect.fromLTWH(70, 0, 80, 32));
      // One that wraps would be broken in a word beside it.
      await show(tester, account(const Text('Confirmation sent')), width: 150);
      expect(tester.getTopLeft(end), const Offset(0, 32));
    });
  });

  testWidgets('a control under the words takes its taps', (tester) async {
    var taps = 0;
    await show(
      tester,
      row(
        words: 'Notifications',
        end: GestureDetector(
          key: const ValueKey('end'),
          behavior: HitTestBehavior.opaque,
          onTap: () => taps += 1,
          child: const SizedBox(width: 52, height: 32),
        ),
      ),
      width: 150,
    );
    expect(tester.getTopLeft(end), const Offset(0, 12));
    await tester.tap(end);
    expect(taps, 1);
  });

  testWidgets('a screen reader hears the words, then the end', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final value in ['Off', _mail]) {
      await show(tester, MergeSemantics(child: row(value: value)));
      expect(tester.getSemantics(layout).label, 'Email\n$value');
    }
    semantics.dispose();
  });
}
