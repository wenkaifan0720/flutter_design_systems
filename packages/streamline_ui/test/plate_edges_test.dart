// Where the parts on a dialog and a sheet stand, read from painted ink in
// Jost: the title, the speed lines, the labels, the field frames and the
// main key share one start edge and one end edge, and the first label stands
// as far below the lines as a label below the field above it.
import 'dart:typed_data';

import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

// Shots at twice the size: half a pixel is one pixel of the shot.
const double _dpr = 2;

// A pixel carries ink where it differs from the plate by this much in any
// channel, out of 255: a frame's rim by night as well as a letter's edge.
const int _visible = 32;

/// A shot's ink, read against the plate it lies on.
class _Shot {
  _Shot(this.bytes, this.width, this.origin);

  final ByteData bytes;
  final int width;

  /// Where the shot's top left corner stands on the screen.
  final Offset origin;

  int _channel(int x, int y, int c) => bytes.getUint8((y * width + x) * 4 + c);

  // How far a pixel differs from the plate, sampled in the same row.
  int _ink(int x, int y, int plate) {
    var most = 0;
    for (var c = 0; c < 3; c++) {
      final d = (_channel(x, y, c) - _channel(plate, y, c)).abs();
      if (d > most) most = d;
    }
    return most;
  }

  int _x(double v) => ((v - origin.dx) * _dpr).round();
  int _y(double v) => ((v - origin.dy) * _dpr).round();

  /// The first and last columns, on the screen, where [band]'s rows carry
  /// ink, searched between [from] and [to]; the plate is sampled at [plate].
  (double, double) columns(Rect band, double plate, double from, double to) {
    final inked = [
      for (var x = _x(from); x < _x(to); x++)
        if ([
          for (var y = _y(band.top); y < _y(band.bottom); y++)
            _ink(x, y, _x(plate)),
        ].any((d) => d >= _visible))
          x,
    ];
    return (
      origin.dx + inked.first / _dpr,
      origin.dx + (inked.last + 1) / _dpr,
    );
  }

  /// The first and last rows, on the screen, where [band] carries ink.
  (double, double) rows(Rect band, double plate) {
    final inked = [
      for (var y = _y(band.top); y < _y(band.bottom); y++)
        if ([
          for (var x = _x(band.left); x < _x(band.right); x++)
            _ink(x, y, _x(plate)),
        ].any((d) => d >= _visible))
          y,
    ];
    return (
      origin.dy + inked.first / _dpr,
      origin.dy + (inked.last + 1) / _dpr,
    );
  }
}

typedef _Words = ({
  String title,
  String starts,
  String ends,
  String project,
  String note,
  String add,
});

/// A plate holding [title] over [content], with [action] at its foot.
typedef _Plate = Widget Function(Widget? title, Widget content, Widget? action);

void main() {
  setUpAll(streamlineLoadFonts);

  const ltr = (
    title: 'Add entry',
    starts: 'Starts',
    ends: 'Ends',
    project: 'Project',
    note: 'Work note',
    add: 'Add entry',
  );
  const rtl = (
    title: 'إضافة سجل',
    starts: 'يبدأ',
    ends: 'ينتهي',
    project: 'المشروع',
    note: 'ملاحظة',
    add: 'إضافة',
  );

  Widget form(_Words w) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: streamlineFieldSpacing,
    children: [
      StreamlineDateTimePicker(
        label: w.starts,
        value: DateTime(2026, 11, 20, 9),
        firstDate: DateTime(2020),
        lastDate: DateTime(2040, 12, 31),
        onChanged: (_) {},
      ),
      StreamlineTimePicker(
        label: w.ends,
        value: const StreamlineTimeOfDay(hour: 10, minute: 0),
        onChanged: (_) {},
      ),
      StreamlineSelect<int>(
        label: w.project,
        value: 1,
        items: const [StreamlineSelectItem(value: 1, label: 'Open studio')],
        onChanged: (_) {},
      ),
      StreamlineTextField(label: w.note, minLines: 2, maxLines: 5),
    ],
  );

  Future<void> check(
    WidgetTester tester, {
    required _Plate plate,
    required _Words w,
    required bool night,
    required bool right,
    required bool lines,
  }) async {
    final mode = '${night ? 'night' : 'day'}, ${right ? 'rtl' : 'ltr'}';
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    Future<_Shot> shoot(Widget child) async {
      await tester.pumpWidget(
        host(
          night: night,
          rtl: right,
          locale: right ? const Locale('ar') : null,
          RepaintBoundary(
            key: key,
            // Room for the crest and the plate's shadow.
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
              child: child,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(
        () => boundary.toImage(pixelRatio: _dpr),
      ))!;
      addTearDown(image.dispose);
      return _Shot(
        (await tester.runAsync(() async => (await image.toByteData())!))!,
        image.width,
        tester.getTopLeft(find.byKey(key)),
      );
    }

    String shown(String s) => right ? s : s.toUpperCase();
    final texts = [
      w.title,
      for (final l in [w.starts, w.ends, w.project, w.note]) shown(l),
    ];

    final shot = await shoot(
      plate(
        Text(w.title),
        form(w),
        StreamlineButton.primary(onPressed: () {}, child: Text(w.add)),
      ),
    );
    // The content's edges: the title's box spans them.
    final content = tester.getRect(find.text(w.title));
    final from = content.left - 14, to = content.right + 14;
    // The plate, clear of the content and the bezel.
    final plateAt = right ? content.right + 12 : content.left - 12;
    final start = right ? content.right : content.left;
    final end = right ? content.left : content.right;
    double first((double, double) c) => right ? c.$2 : c.$1;
    double last((double, double) c) => right ? c.$1 : c.$2;

    // Where each text's ink starts, and the words themselves to set again.
    final inkOf = <String, double>{};
    final spans = <String, InlineSpan>{};
    for (final t in texts) {
      final words = find.text(t);
      final box = tester.getRect(words);
      // Every text's box stands on the start edge.
      expect(
        right ? box.right : box.left,
        closeTo(start, 0.01),
        reason: '$t box ($mode)',
      );
      inkOf[t] = first(shot.columns(box, plateAt, from, to));
      spans[t] = tester.renderObject<RenderParagraph>(words).text;
    }

    final parts = <String, (double?, double?)>{};
    Rect? linesBox;
    if (lines) {
      linesBox = tester.getRect(
        find.byWidgetPredicate(
          (v) =>
              v is CustomPaint && '${v.painter.runtimeType}' == '_LinesPainter',
        ),
      );
      // Only the rows the lines are painted in: 10 under the title, three
      // 5 apart and 1.6 thick.
      linesBox = Rect.fromLTWH(linesBox.left, linesBox.top, linesBox.width, 22);
      final ink = shot.columns(linesBox, plateAt, from, to);
      parts['lines'] = (first(ink), last(ink));
    }
    for (final (label, field) in [
      (w.starts, StreamlineDateTimePicker),
      (w.ends, StreamlineTimePicker),
      (w.project, StreamlineSelect<int>),
      (w.note, StreamlineTextField),
    ]) {
      final over = tester.getRect(find.text(shown(label)));
      final frame = tester.getRect(find.byType(field));
      final window = Rect.fromLTRB(
        frame.left,
        over.bottom + 12,
        frame.right,
        frame.bottom - 12,
      );
      final ink = shot.columns(window, plateAt, from, to);
      parts['field $label'] = (first(ink), last(ink));
    }
    final keyBox = tester.getRect(
      find.widgetWithText(StreamlineButton, shown(w.add)),
    );
    parts['main key'] = (null, last(shot.columns(keyBox, plateAt, from, to)));
    for (final MapEntry(key: part, value: (s, e)) in parts.entries) {
      if (s != null) {
        expect(s, closeTo(start, 0.5), reason: '$part start ($mode)');
      }
      if (e != null) {
        expect(e, closeTo(end, 0.5), reason: '$part end ($mode)');
      }
    }

    if (linesBox != null) {
      // From the lines to the first label, as from a field to the label
      // below it: the lines and the frame by painted ink, the labels by
      // their boxes (an Arabic hamza rises above its own).
      final firstTop = tester.getRect(find.text(shown(w.starts))).top;
      final secondTop = tester.getRect(find.text(shown(w.ends))).top;
      final linesFoot = shot.rows(linesBox, plateAt).$2;
      final starts = tester.getRect(find.byType(StreamlineDateTimePicker));
      final frameFoot = shot
          .rows(
            Rect.fromLTRB(
              starts.left,
              starts.bottom - 12,
              starts.right,
              starts.bottom + 4,
            ),
            plateAt,
          )
          .$2;
      expect(
        firstTop - linesFoot,
        closeTo(secondTop - frameFoot, 1),
        reason: 'lines to the first label, field to the next ($mode)',
      );
    }

    // The same words, set plainly on the same plate at the content's edge:
    // a letter's ink starts a little inside its own box (S's curve, a stem's
    // side bearing), and the plate is to add nothing to that.
    final plain = await shoot(
      plate(
        null,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            for (final t in texts)
              RichText(
                text: spans[t]!,
                textDirection: right ? TextDirection.rtl : TextDirection.ltr,
              ),
          ],
        ),
        null,
      ),
    );
    for (final (i, t) in texts.indexed) {
      final box = tester.getRect(find.byType(RichText).at(i));
      final own =
          first(plain.columns(box, plateAt, from, to)) -
          (right ? box.right : box.left);
      expect(
        inkOf[t]! - start,
        closeTo(own, 0.5),
        reason: '$t ink against the same words set plainly ($mode)',
      );
    }
  }

  for (final night in [false, true]) {
    for (final right in [false, true]) {
      final w = right ? rtl : ltr;
      final mode = '${night ? 'night' : 'day'}, ${right ? 'rtl' : 'ltr'}';
      for (final width in [340.0, 440.0]) {
        testWidgets('a dialog ${width.round()} wide keeps one start and one '
            'end edge ($mode)', (tester) async {
          await check(
            tester,
            w: w,
            night: night,
            right: right,
            lines: true,
            plate: (title, content, action) => SizedBox(
              width: width,
              child: StreamlineDialog(
                title: title,
                content: content,
                actions: [?action],
              ),
            ),
          );
        });
      }
      testWidgets('a sheet keeps one start and one end edge ($mode)', (
        tester,
      ) async {
        await check(
          tester,
          w: w,
          night: night,
          right: right,
          lines: false,
          plate: (title, content, action) => SizedBox(
            width: 390,
            child: StreamlineSheet(
              title: title,
              footer: [?action],
              child: content,
            ),
          ),
        );
      });
    }
  }
}
