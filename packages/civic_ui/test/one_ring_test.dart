// A style's side replaces a part's own frame, as in Material: one ring, the side's width and colour. Through
// 2.1.0's first cut a notification banner drew the app's side and, inside it, its own band frame as well (two
// rings). Each part that frames itself is drawn by night with a 2-point white side, plain and rounded, and read
// from the pixels inward from its edge: the side, then what it holds, never a second frame.
import 'dart:typed_data';

import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _white = Color(0xFFFFFFFF);

void _none() {}

const _side = BorderSide(color: _white, width: 2);

const _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

const _width = 480;

final _shot = GlobalKey();

Future<ByteData> _draw(
  WidgetTester tester,
  CivicThemeData theme,
  Widget part,
) async {
  tester.view.physicalSize = const Size(480, 360);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: RepaintBoundary(
        key: _shot,
        child: ColoredBox(
          color: theme.background,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(width: 320, child: part),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return data!;
}

int _at(ByteData d, Offset p) {
  final i = (p.dy.floor() * _width + p.dx.floor()) * 4;
  return Color.fromARGB(
    d.getUint8(i + 3),
    d.getUint8(i),
    d.getUint8(i + 1),
    d.getUint8(i + 2),
  ).toARGB32();
}

// From [from], [count] pixels a step of [step] apart: their colours.
List<int> _line(ByteData d, Offset from, Offset step, int count) => [
  for (var k = 0; k < count; k++) _at(d, from + step * k.toDouble()),
];

void main() {
  final night = CivicThemeData.dark();

  // The part, the theme with its slot set to [style], and where its well (what
  // it holds) shows at its start and bottom edges.
  final parts = <(String, Widget, CivicThemeData Function(CivicStyle style))>[
    (
      'a notification banner',
      const CivicNotificationBanner(
        title: Text('Important'),
        child: Text('Zone C permits are paused until 4 May.'),
      ),
      (s) => night.copyWith(bannerStyle: s),
    ),
    (
      'an error banner',
      const CivicNotificationBanner(
        title: Text('There is a problem'),
        tone: CivicTone.error,
        child: Text('Pay by 4 May.'),
      ),
      (s) => night.copyWith(bannerStyle: s),
    ),
    (
      'an error summary',
      const CivicErrorSummary(
        title: Text('There is a problem'),
        autofocus: false,
        errors: [
          CivicErrorSummaryItem(text: 'Enter your full name', onPressed: _none),
        ],
      ),
      (s) => night.copyWith(errorSummaryStyle: s),
    ),
    (
      'a confirmation panel',
      const CivicConfirmationPanel(
        title: Text('Application complete'),
        child: Text('Your reference is HDJ2123F.'),
      ),
      (s) => night.copyWith(panelStyle: s),
    ),
  ];

  for (final (name, part, theme) in parts) {
    for (final shape in <OutlinedBorder?>[null, _round]) {
      testWidgets(
        "$name with a 2-point white side${shape == null ? '' : ' and round corners'} "
        'draws exactly one ring',
        (tester) async {
          final d = await _draw(
            tester,
            theme(CivicStyle.from(side: _side, shape: shape)),
            part,
          );
          final box = tester.getRect(find.byWidget(part));
          final white = _white.toARGB32();
          // Inward from the start and the end edges, halfway down (both on whole
          // pixels): two white pixels, then five of one colour (what the part
          // holds), with no frame of its own between.
          for (final (from, step) in [
            (
              Offset(box.left + 0.5, box.center.dy.floorToDouble() + 0.5),
              const Offset(1, 0),
            ),
            (
              Offset(box.right - 0.5, box.center.dy.floorToDouble() + 0.5),
              const Offset(-1, 0),
            ),
          ]) {
            final run = _line(d, from, step, 7);
            expect(run.take(2), everyElement(white), reason: '$name: the side');
            expect(
              run.skip(2).toSet(),
              hasLength(1),
              reason: '$name: one ring, then what it holds',
            );
          }
        },
      );
    }
  }

  testWidgets("a banner's band keeps its tone behind the title under a side", (
    tester,
  ) async {
    const part = CivicNotificationBanner(
      title: Text('Important'),
      child: Text('Zone C permits are paused until 4 May.'),
    );
    final d = await _draw(
      tester,
      night.copyWith(bannerStyle: CivicStyle.from(side: _side)),
      part,
    );
    final box = tester.getRect(find.byWidget(part));
    // Just inside the side at the top: the band's tone, not the well's.
    expect(
      _at(d, box.topLeft + const Offset(2.5, 2.5)),
      night.action.toARGB32(),
    );
    expect(
      _at(d, box.topLeft + const Offset(2.5, 2.5)),
      isNot(night.background.toARGB32()),
    );
  });

  testWidgets("with no side, the banner keeps Civic's band frame", (
    tester,
  ) async {
    const part = CivicNotificationBanner(
      title: Text('Important'),
      child: Text('Zone C permits are paused until 4 May.'),
    );
    final d = await _draw(tester, night, part);
    final box = tester.getRect(find.byWidget(part));
    final run = _line(
      d,
      Offset(box.left + 0.5, box.bottom - 10.5),
      const Offset(1, 0),
      CivicMetrics.bar.toInt(),
    );
    expect(run, everyElement(night.action.toARGB32()));
  });
}
