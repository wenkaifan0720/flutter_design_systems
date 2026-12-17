// What a surface tells the parts on it (StreamlineSeat), how an app's own container publishes itself, and how a part
// chooses to sit in a seat or stand in its own bezel (StreamlineMerge, StreamlineMergeScope, StreamlineThemeData.merges).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

final _shot = GlobalKey();

Widget _app(
  Widget child, {
  StreamlineMerges merges = const StreamlineMerges(),
}) => StreamlineApp(
  theme: StreamlineThemeData.day().copyWith(merges: merges),
  brightness: Brightness.light,
  home: Center(
    child: RepaintBoundary(
      key: _shot,
      child: SizedBox(width: 360, height: 360, child: Center(child: child)),
    ),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<Uint8List> _pixels(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = (await tester.runAsync(() => box.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  image.dispose();
  return bytes.buffer.asUint8List();
}

// [part] on the page, on a seat, and on a seat it stands separate from.
Future<(Uint8List, Uint8List, Uint8List)> _three(
  WidgetTester tester,
  Widget part, {
  StreamlineMerges merges = const StreamlineMerges(),
  StreamlineMerge? scope,
}) async {
  Future<Uint8List> shot(Widget child) async {
    await tester.pumpWidget(_app(child, merges: merges));
    await _settle(tester);
    return _pixels(tester);
  }

  final page = await shot(part);
  final seat = await shot(
    StreamlineSeat(
      child: scope == null
          ? part
          : StreamlineMergeScope(merge: scope, child: part),
    ),
  );
  final apart = await shot(
    StreamlineSeat(
      child: StreamlineMergeScope(merge: StreamlineMerge.separate, child: part),
    ),
  );
  return (page, seat, apart);
}

class _Probe extends StatelessWidget {
  const _Probe(this.seen);

  final List<StreamlineSeat?> seen;

  @override
  Widget build(BuildContext context) {
    seen.add(StreamlineSeat.maybeOf(context));
    return const SizedBox(height: 10);
  }
}

Widget _button() =>
    StreamlineButton(onPressed: () {}, child: const Text('Board'));

Widget _calendar() => StreamlineCalendar(
  firstDate: DateTime(2026),
  lastDate: DateTime(2026, 12, 31),
  currentDate: DateTime(2026, 3, 9),
  selectedDate: DateTime(2026, 3, 12),
  onDateChanged: (_) {},
);

int _cards(WidgetTester tester) => find
    .descendant(
      of: find.byType(StreamlineCalendar),
      matching: find.byType(StreamlineCard),
    )
    .evaluate()
    .length;

void main() {
  group('read', () {
    testWidgets('on the page, nothing', (tester) async {
      final seen = <StreamlineSeat?>[];
      await tester.pumpWidget(_app(_Probe(seen)));
      expect(seen.last, isNull);
    });

    testWidgets('on a card, a seat', (tester) async {
      final seen = <StreamlineSeat?>[];
      await tester.pumpWidget(_app(StreamlineCard(child: _Probe(seen))));
      expect(seen.last?.seated, isTrue);
    });

    testWidgets('a page inside a card gives the bezels back', (tester) async {
      final seen = <StreamlineSeat?>[];
      await tester.pumpWidget(
        _app(
          StreamlineCard(
            child: StreamlineSeat(seated: false, child: _Probe(seen)),
          ),
        ),
      );
      expect(seen.last?.seated, isFalse);
    });
  });

  group('publish', () {
    testWidgets("an app's own seat: a part sits in it", (tester) async {
      final (page, seat, _) = await _three(tester, _button());
      expect(seat, isNot(page));
    });

    testWidgets("an app's own seat: a calendar has no card of its own", (
      tester,
    ) async {
      await tester.pumpWidget(_app(_calendar()));
      expect(_cards(tester), 1);
      await tester.pumpWidget(_app(StreamlineSeat(child: _calendar())));
      expect(_cards(tester), 0);
    });
  });

  group('choose', () {
    testWidgets('separate, a part stands as on the page', (tester) async {
      final (page, _, apart) = await _three(tester, _button());
      expect(apart, page);
    });

    testWidgets('separate, a calendar keeps its own card on a seat', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          StreamlineSeat(
            child: StreamlineMergeScope(
              merge: StreamlineMerge.separate,
              child: _calendar(),
            ),
          ),
        ),
      );
      expect(_cards(tester), 1);
    });

    testWidgets('the theme, by kind', (tester) async {
      const buttons = StreamlineMerges(
        byKind: {StreamlineButton: StreamlineMerge.separate},
      );
      final (page, seat, _) = await _three(tester, _button(), merges: buttons);
      expect(seat, page);
      final (slider, sliderSeat, _) = await _three(
        tester,
        StreamlineSlider(value: 0.4, onChanged: (_) {}),
        merges: buttons,
      );
      expect(sliderSeat, isNot(slider));
    });

    testWidgets('the theme, for every kind', (tester) async {
      final (page, seat, _) = await _three(
        tester,
        _button(),
        merges: const StreamlineMerges(fallback: StreamlineMerge.separate),
      );
      expect(seat, page);
    });

    testWidgets('a scope stands over the theme', (tester) async {
      const apart = StreamlineMerges(fallback: StreamlineMerge.separate);
      final (page, seat, _) = await _three(
        tester,
        _button(),
        merges: apart,
        scope: StreamlineMerge.merge,
      );
      expect(seat, isNot(page));
    });

    testWidgets("a sparkline's ink reads the enamel whatever it chooses", (
      tester,
    ) async {
      const line = StreamlineSparkline(
        values: [3, 5, 4, 7, 6, 9],
        semanticLabel: 'Fares',
      );
      final (_, seat, apart) = await _three(tester, line);
      expect(apart, seat);
    });
  });

  test('StreamlineMerges: of, equality, copyWith, theme', () {
    const m = StreamlineMerges(
      byKind: {StreamlineButton: StreamlineMerge.separate},
    );
    expect(m.of(StreamlineButton), StreamlineMerge.separate);
    expect(m.of(StreamlineSlider), StreamlineMerge.merge);
    expect(m.of(null), StreamlineMerge.merge);
    expect(
      m,
      const StreamlineMerges(
        byKind: {StreamlineButton: StreamlineMerge.separate},
      ),
    );
    expect(m.hashCode, m.copyWith().hashCode);
    expect(
      m.copyWith(fallback: StreamlineMerge.separate).of(null),
      StreamlineMerge.separate,
    );
    final a = StreamlineThemeData.day();
    final b = a.copyWith(merges: m);
    expect(b.merges, m);
    expect(a.merges, const StreamlineMerges());
    expect(b, isNot(a));
    expect(b.copyWith().merges, m);
  });
}
