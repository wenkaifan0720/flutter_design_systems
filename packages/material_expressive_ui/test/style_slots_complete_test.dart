// 2.1: every part reads every style slot that applies to what it draws
// (style-slots-complete): a style's own size and most size bound the face,
// its elevation and shadows are cast under it, its corners lie over its
// outline. One group per control family, each against the part as it ships.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/src/material_expressive/parts/state_container.dart';

Widget _app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 320,
}) => ExpressiveApp(
  debugShowCheckedModeBanner: false,
  theme: ExpressiveThemeData.baseline(),
  home: Directionality(
    textDirection: direction,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: width,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: RepaintBoundary(child: child),
        ),
      ),
    ),
  ),
);

ExpressiveComponentThemeData _style({
  Size? fixed,
  Size? maximum,
  double? elevation,
  List<BoxShadow>? shadows,
}) => ExpressiveComponentThemeData(
  fixedSize: fixed == null ? null : WidgetStatePropertyAll(fixed),
  maximumSize: maximum == null ? null : WidgetStatePropertyAll(maximum),
  elevation: elevation == null ? null : WidgetStatePropertyAll(elevation),
  shadows: shadows == null ? null : WidgetStatePropertyAll(shadows),
);

/// The pixels the first repaint boundary under [of] draws.
Future<Uint8List> _pixels(WidgetTester tester, Finder of) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.ancestor(of: of, matching: find.byType(RepaintBoundary)).first,
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

typedef _Image = ({Uint8List px, int width, int x0, int y0});

/// The pixels under [of], with the image's width and where [of] stands in it.
Future<_Image> _image(WidgetTester tester, Finder of) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.ancestor(of: of, matching: find.byType(RepaintBoundary)).first,
  );
  final at = tester.getTopLeft(of.first) - boundary.localToGlobal(Offset.zero);
  final out = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (
      px: data!.buffer.asUint8List(),
      width: width,
      x0: at.dx.round(),
      y0: at.dy.round(),
    );
  });
  return out!;
}

bool _near(Uint8List px, int i, Color c) =>
    (px[i] - (c.r * 255).round()).abs() <= 24 &&
    (px[i + 1] - (c.g * 255).round()).abs() <= 24 &&
    (px[i + 2] - (c.b * 255).round()).abs() <= 24 &&
    px[i + 3] > 200;

/// How many pixels of row [y], from [x] on, are [c].
int _run(_Image im, int x, int y, Color c) {
  var n = 0;
  while (x + n < im.width && _near(im.px, ((y * im.width) + x + n) * 4, c)) {
    n++;
  }
  return n;
}

/// The longest run of [c] down column [x], rows [top] to [bottom].
int _columnRun(_Image im, int x, int top, int bottom, Color c) {
  var best = 0, n = 0;
  for (var y = top; y < bottom && y * im.width < im.px.length ~/ 4; y++) {
    n = _near(im.px, ((y * im.width) + x) * 4, c) ? n + 1 : 0;
    if (n > best) best = n;
  }
  return best;
}

/// Whether any pixel is [c].
bool _any(_Image im, Color c) {
  for (var i = 0; i < im.px.length; i += 4) {
    if (_near(im.px, i, c)) return true;
  }
  return false;
}

const _green = Color(0xFF00FF00);
final _error = ExpressiveThemeData.baseline().colors.error;
const _plainGreen2 = ExpressiveComponentThemeData(
  side: WidgetStatePropertyAll(BorderSide(color: _green, width: 2)),
);

/// [style]'s pixels against none's for [build], padded so shadows show.
Future<bool> _drawsDifferently(
  WidgetTester tester,
  Widget Function(ExpressiveComponentThemeData? style) build,
  ExpressiveComponentThemeData style,
  Type type, {
  double width = 320,
}) async {
  Future<Uint8List> shot(ExpressiveComponentThemeData? s) async {
    await tester.pumpWidget(
      _app(
        Padding(padding: const EdgeInsets.all(16), child: build(s)),
        width: width,
      ),
    );
    await tester.pumpAndSettle();
    return _pixels(tester, find.byType(type));
  }

  final own = await shot(null);
  return !listEquals(await shot(style), own);
}

Future<void> _keepsTarget(WidgetTester tester, Widget child) async {
  final semantics = tester.ensureSemantics();
  await tester.pumpWidget(_app(child));
  await tester.pumpAndSettle();
  await expectLater(
    tester,
    meetsGuideline(
      const MinimumTapTargetGuideline(
        size: Size.square(40),
        link: 'the touch floor',
      ),
    ),
  );
  semantics.dispose();
}

const _square = ExpressiveComponentThemeData(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.none)),
);

/// The decorated boxes under [of], outermost first.
List<ShapeDecoration> _faces(WidgetTester tester, Finder of) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: of, matching: find.byType(DecoratedBox)),
    )
    .map((b) => b.decoration)
    .whereType<ShapeDecoration>()
    .toList();

/// A colour's relative luminance (WCAG).
double _luminance(int r, int g, int b) {
  double lin(int v) {
    final s = v / 255;
    return s <= .04045
        ? s / 12.92
        : math.pow((s + .055) / 1.055, 2.4).toDouble();
  }

  return .2126 * lin(r) + .7152 * lin(g) + .0722 * lin(b);
}

/// The contrast against [ground] of the first pixel down (or up, when
/// [fromBottom]) the column at [at] of [of]'s width that is not [ground]:
/// the part's edge. 1 when every pixel is the ground.
Future<double> _edgeContrast(
  WidgetTester tester,
  Finder of,
  Color ground, {
  double at = .5,
  bool fromBottom = false,
}) async {
  final im = await _image(tester, of);
  final size = tester.getSize(of);
  final x = im.x0 + (size.width * at).round();
  final rows = [
    for (var y = 0; y < size.height.round(); y++)
      fromBottom ? size.height.round() - 1 - y : y,
  ];
  final gr = (ground.r * 255).round(),
      gg = (ground.g * 255).round(),
      gb = (ground.b * 255).round();
  for (final row in rows) {
    final i = ((im.y0 + row) * im.width + x) * 4;
    final r = im.px[i], g = im.px[i + 1], b = im.px[i + 2];
    if ((r - gr).abs() + (g - gg).abs() + (b - gb).abs() <= 6) continue;
    final a = _luminance(r, g, b), z = _luminance(gr, gg, gb);
    return (math.max(a, z) + .05) / (math.min(a, z) + .05);
  }
  return 1;
}

void _noop(Object? _) {}

void main() {
  group('a switch', () {
    Finder track() => find
        .descendant(
          of: find.byType(ExpressiveSwitch),
          matching: find.byType(DecoratedBox),
        )
        .first;

    Widget switchOf(ExpressiveComponentThemeData? style, {bool value = true}) =>
        ExpressiveSwitch(value: value, onChanged: (_) {}, style: style);

    testWidgets('takes its own size, its thumb inside it', (tester) async {
      await tester.pumpWidget(
        _app(switchOf(_style(fixed: const Size(40, 20)))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(track()), const Size(40, 20));
      final thumb = find
          .descendant(of: track(), matching: find.byType(DecoratedBox))
          .first;
      expect(tester.getSize(thumb).height, lessThanOrEqualTo(20));
      expect(
        tester.getRect(track()).contains(tester.getRect(thumb).center),
        isTrue,
      );
    });

    testWidgets('keeps inside its most size', (tester) async {
      await tester.pumpWidget(
        _app(switchOf(_style(maximum: const Size(44, 24)))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(track()), const Size(44, 24));
    });

    testWidgets('draws its corners over the capsule', (tester) async {
      await tester.pumpWidget(
        _app(
          switchOf(
            const ExpressiveComponentThemeData(
              corners: WidgetStatePropertyAll(
                RawCorners.all(RawCorner.extraSmall),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final own = _faces(tester, find.byType(ExpressiveSwitch)).first.shape;
      expect(own, isNot(isA<StadiumBorder>()));
      final rect = tester.getRect(track());
      final path = own.getOuterPath(rect);
      // A 4 px corner leaves the capsule's cut-away corner inside.
      expect(path.contains(rect.topLeft + const Offset(3, 3)), isTrue);
    });

    testWidgets('a small switch keeps a 40 px target', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(switchOf(_style(fixed: const Size(32, 16)))),
      );
      await tester.pumpAndSettle();
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(
            size: Size.square(40),
            link: 'the touch floor',
          ),
        ),
      );
      semantics.dispose();
    });

    testWidgets('an off thumb sits at the start in RTL', (tester) async {
      await tester.pumpWidget(
        _app(
          switchOf(_style(fixed: const Size(48, 24)), value: false),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(track());
      final thumb = tester.getRect(
        find.descendant(of: track(), matching: find.byType(DecoratedBox)).first,
      );
      expect(thumb.center.dx, greaterThan(rect.center.dx));
    });
  });

  group('a slider', () {
    Widget sliderOf(
      ExpressiveComponentThemeData? style, {
      double value = 0.5,
    }) => ExpressiveSlider(value: value, onChanged: (_) {}, style: style);

    Finder handle(Finder slider) => find
        .descendant(
          of: slider,
          matching: find.byWidgetPredicate(
            (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
          ),
        )
        .first;

    Future<Uint8List> drawn(
      WidgetTester tester,
      ExpressiveComponentThemeData? style,
    ) async {
      await tester.pumpWidget(
        _app(
          Padding(padding: const EdgeInsets.all(16), child: sliderOf(style)),
        ),
      );
      await tester.pumpAndSettle();
      return _pixels(tester, find.byType(ExpressiveSlider));
    }

    testWidgets('takes its own length, keeping its height', (tester) async {
      await tester.pumpWidget(_app(sliderOf(null)));
      await tester.pumpAndSettle();
      final own = tester.getSize(find.byType(ExpressiveSlider)).height;
      await tester.pumpWidget(
        _app(sliderOf(_style(fixed: const Size(200, 16)))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(ExpressiveSlider)), Size(200, own));
    });

    testWidgets('keeps inside its most length', (tester) async {
      await tester.pumpWidget(
        _app(sliderOf(_style(maximum: const Size(150, double.infinity)))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(ExpressiveSlider)).width, 150);
    });

    testWidgets('a vertical slider takes its own height', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveVerticalSlider(
            value: 0.5,
            onChanged: (_) {},
            style: _style(fixed: const Size(8, 180)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(ExpressiveVerticalSlider)).height, 180);
    });

    testWidgets('draws its corners on the handle', (tester) async {
      final own = await drawn(tester, null);
      expect(
        await drawn(
          tester,
          const ExpressiveComponentThemeData(
            corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.none)),
          ),
        ),
        isNot(own),
      );
    });

    testWidgets('lifts its handle by elevation and shadows', (tester) async {
      final flat = await drawn(tester, null);
      expect(await drawn(tester, _style(elevation: 6)), isNot(flat));
      expect(
        await drawn(
          tester,
          _style(
            shadows: const [
              BoxShadow(color: Color(0xFF00FF00), offset: Offset(0, 4)),
            ],
          ),
        ),
        isNot(flat),
      );
    });

    testWidgets('a short slider keeps a 40 px target', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(sliderOf(_style(fixed: const Size(120, 16)))),
      );
      await tester.pumpAndSettle();
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(
            size: Size.square(40),
            link: 'the touch floor',
          ),
        ),
      );
      semantics.dispose();
    });

    testWidgets('its least value sits at the start in RTL', (tester) async {
      await tester.pumpWidget(
        _app(
          sliderOf(_style(fixed: const Size(200, 16)), value: 0),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      final slider = find.byType(ExpressiveSlider);
      expect(tester.getSize(slider).width, 200);
      expect(
        tester.getRect(handle(slider)).center.dx,
        greaterThan(tester.getRect(slider).center.dx),
      );
    });
  });

  group('an avatar', () {
    Widget avatar(ExpressiveComponentThemeData? style) =>
        ExpressiveAvatar(name: 'Ada Lovelace', style: style);

    testWidgets('takes its own size', (tester) async {
      await tester.pumpWidget(_app(avatar(_style(fixed: const Size(56, 40)))));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(ExpressiveAvatar)), const Size(56, 40));
    });

    testWidgets('keeps inside its most size', (tester) async {
      await tester.pumpWidget(
        _app(avatar(_style(maximum: const Size(24, 24)))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(ExpressiveAvatar)), const Size(24, 24));
    });

    testWidgets('draws its corners over the circle', (tester) async {
      expect(
        await _drawsDifferently(tester, avatar, _square, ExpressiveAvatar),
        isTrue,
      );
    });

    testWidgets('casts its elevation and its shadows', (tester) async {
      expect(
        await _drawsDifferently(
          tester,
          avatar,
          _style(elevation: 6),
          ExpressiveAvatar,
        ),
        isTrue,
      );
      expect(
        await _drawsDifferently(
          tester,
          avatar,
          _style(
            shadows: const [BoxShadow(color: _green, offset: Offset(0, 4))],
          ),
          ExpressiveAvatar,
        ),
        isTrue,
      );
    });

    testWidgets("a group's faces take its own size", (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveAvatarGroup(
            members: const [
              ExpressiveAvatarGroupMember('Ada'),
              ExpressiveAvatarGroupMember('Bo'),
            ],
            style: _style(fixed: const Size(48, 48)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Two faces, the second 4dp after the first.
      expect(
        tester.getSize(find.byType(ExpressiveAvatarGroup)),
        const Size(48 + 4 + 48, 48),
      );
    });
  });

  group('page dots', () {
    Widget dots(ExpressiveComponentThemeData? style) => ExpressivePageDots(
      pageCount: 5,
      page: 1,
      onChanged: (_) {},
      style: style,
    );

    testWidgets('take their own width, keeping a 40 px target', (tester) async {
      await tester.pumpWidget(_app(dots(_style(fixed: const Size(160, 16)))));
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(ExpressivePageDots));
      expect(size.width, 160);
      expect(size.height, greaterThanOrEqualTo(40));
      await _keepsTarget(tester, dots(_style(fixed: const Size(160, 16))));
    });

    testWidgets('draw their corners', (tester) async {
      expect(
        await _drawsDifferently(tester, dots, _square, ExpressivePageDots),
        isTrue,
      );
    });
  });

  group('a toggle group', () {
    Widget group(ExpressiveComponentThemeData? style) =>
        ExpressiveToggleGroup<int>(
          segments: const [
            ExpressiveButtonSegment(0, Text('Day')),
            ExpressiveButtonSegment(1, Text('Week')),
          ],
          value: 0,
          onChanged: (_) {},
          style: style,
        );

    Finder segment() => find
        .descendant(
          of: find.byType(ExpressiveToggleGroup<int>),
          matching: find.byType(ExpressiveStateContainer),
        )
        .first;

    testWidgets('a segment takes its own size', (tester) async {
      await tester.pumpWidget(_app(group(_style(fixed: const Size(56, 32)))));
      await tester.pumpAndSettle();
      expect(tester.getSize(segment()), const Size(56, 32));
    });

    testWidgets('a small segment keeps a 40 px target', (tester) async {
      await _keepsTarget(tester, group(_style(fixed: const Size(56, 24))));
    });

    testWidgets("its segments take a style's padding", (tester) async {
      await tester.pumpWidget(_app(group(null)));
      await tester.pumpAndSettle();
      final own = tester.getSize(segment()).width;
      await tester.pumpWidget(
        _app(
          group(
            const ExpressiveComponentThemeData(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 40),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(segment()).width, greaterThan(own));
    });

    testWidgets('casts its elevation', (tester) async {
      expect(
        await _drawsDifferently(
          tester,
          group,
          _style(elevation: 6),
          ExpressiveToggleGroup<int>,
        ),
        isTrue,
      );
    });

    testWidgets('holds its own size in RTL', (tester) async {
      await tester.pumpWidget(
        _app(
          group(_style(fixed: const Size(56, 32))),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(segment()), const Size(56, 32));
    });
  });

  group('the error colour', () {
    testWidgets('a field frame: a plain 2 px side draws the error colour at '
        '2 px', (tester) async {
      await tester.pumpWidget(
        _app(
          const ExpressiveFieldFrame(
            states: <WidgetState>{WidgetState.error},
            style: _plainGreen2,
            child: SizedBox(width: 200, height: 40),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final im = await _image(tester, find.byType(ExpressiveFieldFrame));
      final mid =
          im.y0 + tester.getSize(find.byType(ExpressiveFieldFrame)).height ~/ 2;
      expect(_any(im, _green), isFalse);
      expect(_run(im, im.x0, mid, _error), inInclusiveRange(2, 3));
    });

    testWidgets('a text field: a plain 2 px side draws the error colour at '
        '2 px', (tester) async {
      await tester.pumpWidget(
        _app(
          const ExpressiveTextField(
            labelText: 'Name',
            errorText: 'Required',
            style: _plainGreen2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final im = await _image(tester, find.byType(ExpressiveTextField));
      final face = find
          .descendant(
            of: find.byType(ExpressiveTextField),
            // The field's container, its private layout widget.
            matching: find.byWidgetPredicate(
              (w) => '${w.runtimeType}' == '_FieldLayout',
            ),
          )
          .first;
      final origin = tester.getTopLeft(find.byType(ExpressiveTextField));
      final rect = tester.getRect(face).shift(-origin);
      // The indicator (a filled field's line, an outlined field's edge)
      // down the face's middle.
      expect(_any(im, _green), isFalse);
      expect(
        _columnRun(
          im,
          im.x0 + rect.center.dx.round(),
          im.y0 + rect.top.round(),
          im.y0 + rect.bottom.round() + 1,
          _error,
        ),
        inInclusiveRange(2, 3),
      );
    });

    testWidgets('a file upload keeps the error colour', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveFileUpload(
            labelText: 'Drop files here',
            onBrowse: () {},
            errorText: 'Too large',
            style: _plainGreen2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final im = await _image(tester, find.byType(ExpressiveFileUpload));
      expect(_any(im, _green), isFalse);
    });

    testWidgets('a code field keeps the error colour', (tester) async {
      await tester.pumpWidget(
        _app(
          const ExpressiveInputOtp(
            length: 4,
            isError: true,
            style: _plainGreen2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final im = await _image(tester, find.byType(ExpressiveInputOtp));
      expect(_any(im, _green), isFalse);
    });

    testWidgets('a side that names its error colour keeps it', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveFieldFrame(
            states: const <WidgetState>{WidgetState.error},
            style: ExpressiveComponentThemeData(
              side: WidgetStateProperty.resolveWith(
                (s) => BorderSide(
                  color: s.contains(WidgetState.error)
                      ? _green
                      : const Color(0xFF0000FF),
                  width: 2,
                ),
              ),
            ),
            child: const SizedBox(width: 200, height: 40),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final im = await _image(tester, find.byType(ExpressiveFieldFrame));
      expect(_any(im, _green), isTrue);
    });
  });

  group('a field frame, a code field, a file upload', () {
    testWidgets('a field frame takes its own height below 56', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveFieldFrame(
            states: const <WidgetState>{},
            style: _style(fixed: const Size(200, 40)),
            child: const SizedBox(width: 120, height: 24),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ExpressiveFieldFrame)),
        const Size(200, 40),
      );
    });

    testWidgets('small code cells keep a 40 px target', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveInputOtp(
            length: 4,
            style: _style(fixed: const Size(28, 24)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final cells = find.descendant(
        of: find.byType(ExpressiveInputOtp),
        matching: find.byWidgetPredicate(
          (w) => w is SizedBox && w.width == 28 && w.height == 24,
        ),
      );
      expect(cells, findsNWidgets(4));
      expect(tester.getSize(cells.first), const Size(28, 24));
      expect(
        tester.getSize(find.byType(ExpressiveInputOtp)).height,
        greaterThanOrEqualTo(40),
      );
    });

    testWidgets('a file upload takes its own size and corners', (tester) async {
      Widget upload(ExpressiveComponentThemeData? style) =>
          ExpressiveFileUpload(
            labelText: 'Drop files here',
            onBrowse: () {},
            style: style,
          );
      await tester.pumpWidget(
        _app(upload(_style(fixed: const Size(280, 240)))),
      );
      await tester.pumpAndSettle();
      final area = find
          .descendant(
            of: find.byType(ExpressiveFileUpload),
            matching: find.byType(ExpressiveSurface),
          )
          .first;
      expect(tester.getSize(area), const Size(280, 240));
      expect(
        await _drawsDifferently(tester, upload, _square, ExpressiveFileUpload),
        isTrue,
      );
    });
  });

  group('a sheet handle, a timeline, a colour picker', () {
    testWidgets('a drag handle takes its own size', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveSheetDragHandle(style: _style(fixed: const Size(48, 6))),
        ),
      );
      await tester.pumpAndSettle();
      final bar = find
          .descendant(
            of: find.byType(ExpressiveSheetDragHandle),
            matching: find.byType(DecoratedBox),
          )
          .first;
      expect(tester.getSize(bar), const Size(48, 6));
    });

    testWidgets("a timeline takes a style's padding and corners", (
      tester,
    ) async {
      Widget timeline(ExpressiveComponentThemeData? style) =>
          ExpressiveTimeline(
            entries: const [
              ExpressiveTimelineEntry(title: Text('Ordered')),
              ExpressiveTimelineEntry(title: Text('Shipped')),
            ],
            currentStep: 0,
            style: style,
          );
      await tester.pumpWidget(_app(timeline(null)));
      await tester.pumpAndSettle();
      final own = tester.getSize(find.byType(ExpressiveTimeline)).height;
      await tester.pumpWidget(
        _app(
          timeline(
            const ExpressiveComponentThemeData(
              padding: WidgetStatePropertyAll(EdgeInsets.all(12)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(ExpressiveTimeline)).height, own + 24);
      expect(
        await _drawsDifferently(tester, timeline, _square, ExpressiveTimeline),
        isTrue,
      );
    });

    testWidgets('a colour picker takes its most width', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveColorPicker(
            value: const Color(0xFF6750A4),
            onChanged: (_) {},
            style: _style(maximum: const Size(240, double.infinity)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ExpressiveColorPicker)).width,
        lessThanOrEqualTo(240),
      );
    });
  });

  group('a checkbox and a radio', () {
    Finder painted(Type part, String painter) => find.descendant(
      of: find.byType(part),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter.runtimeType.toString() == painter,
      ),
    );

    Widget checkbox(ExpressiveComponentThemeData? style) =>
        ExpressiveCheckbox(value: true, onChanged: (_) {}, style: style);
    Widget radio(ExpressiveComponentThemeData? style) =>
        ExpressiveRadio(selected: true, onPressed: () {}, style: style);

    testWidgets('a checkbox draws its own size, keeping a 40 px target', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(checkbox(_style(fixed: const Size.square(28)))),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(painted(ExpressiveCheckbox, '_CheckboxPainter')),
        const Size.square(28),
      );
      await _keepsTarget(
        tester,
        checkbox(_style(fixed: const Size.square(12))),
      );
    });

    testWidgets('a checkbox keeps inside its most size', (tester) async {
      await tester.pumpWidget(
        _app(checkbox(_style(maximum: const Size.square(14)))),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(painted(ExpressiveCheckbox, '_CheckboxPainter')),
        const Size.square(14),
      );
    });

    testWidgets('a radio draws its own size, keeping a 40 px target', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(radio(_style(fixed: const Size.square(28)))),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(painted(ExpressiveRadio, '_RadioPainter')),
        const Size.square(28),
      );
      await _keepsTarget(tester, radio(_style(fixed: const Size.square(12))));
    });

    testWidgets('both draw their corners', (tester) async {
      const round = ExpressiveComponentThemeData(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
      );
      expect(
        await _drawsDifferently(tester, checkbox, round, ExpressiveCheckbox),
        isTrue,
      );
      expect(
        await _drawsDifferently(tester, radio, _square, ExpressiveRadio),
        isTrue,
      );
    });

    testWidgets('a checkbox holds its own size in RTL', (tester) async {
      await tester.pumpWidget(
        _app(
          checkbox(_style(fixed: const Size.square(28))),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(painted(ExpressiveCheckbox, '_CheckboxPainter')),
        const Size.square(28),
      );
    });
  });

  group('bars, panes and sections', () {
    const round = ExpressiveComponentThemeData(
      corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.large)),
    );

    testWidgets('an app bar draws its corners and casts its elevation', (
      tester,
    ) async {
      Widget bar(ExpressiveComponentThemeData? style) =>
          ExpressiveAppBar(title: const Text('Inbox'), style: style);
      expect(
        await _drawsDifferently(tester, bar, round, ExpressiveAppBar),
        isTrue,
      );
      expect(
        await _drawsDifferently(
          tester,
          bar,
          _style(elevation: 6),
          ExpressiveAppBar,
        ),
        isTrue,
      );
    });

    testWidgets('a menu bar draws its corners and casts its elevation', (
      tester,
    ) async {
      Widget bar(ExpressiveComponentThemeData? style) => ExpressiveMenuBar(
        menus: [
          ExpressiveMenuBarEntry(
            'File',
            children: [ExpressiveMenuBarEntry('New', onPressed: () {})],
          ),
        ],
        style: style,
      );
      expect(
        await _drawsDifferently(tester, bar, round, ExpressiveMenuBar),
        isTrue,
      );
      expect(
        await _drawsDifferently(
          tester,
          bar,
          _style(elevation: 6),
          ExpressiveMenuBar,
        ),
        isTrue,
      );
    });

    testWidgets("a pane divider's grip takes its corners", (tester) async {
      Widget panes(ExpressiveComponentThemeData? style) => SizedBox(
        width: 288,
        height: 160,
        child: ExpressiveResizable(
          first: const SizedBox.expand(),
          second: const SizedBox.expand(),
          style: style,
        ),
      );
      expect(
        await _drawsDifferently(tester, panes, _square, ExpressiveResizable),
        isTrue,
      );
    });

    testWidgets("a scroll area's thumb takes its corners", (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      Widget area(ExpressiveComponentThemeData? style) => SizedBox(
        width: 288,
        height: 160,
        child: ExpressiveScrollArea(
          controller: controller,
          alwaysShown: true,
          style: style,
          child: ListView(
            controller: controller,
            children: [for (var i = 0; i < 40; i++) Text('Row $i')],
          ),
        ),
      );
      expect(
        await _drawsDifferently(tester, area, _square, ExpressiveScrollArea),
        isTrue,
      );
    });

    testWidgets("a table's rows cast its elevation, as a table and stacked", (
      tester,
    ) async {
      Widget table(ExpressiveComponentThemeData? style) => ExpressiveTable(
        columns: const [
          ExpressiveTableColumn(Text('Plant')),
          ExpressiveTableColumn(Text('Water'), numeric: true),
        ],
        rows: const [
          ExpressiveTableRow(['Fern', '200 ml']),
          ExpressiveTableRow(['Cactus', '50 ml'], selected: true),
        ],
        style: style,
      );
      for (final width in [320.0, 760.0]) {
        expect(
          await _drawsDifferently(
            tester,
            table,
            _style(elevation: 6),
            ExpressiveTable,
            width: width,
          ),
          isTrue,
          reason: '$width px',
        );
      }
    });

    testWidgets('a still list row casts its elevation', (tester) async {
      expect(
        await _drawsDifferently(
          tester,
          (style) =>
              ExpressiveListTile(title: const Text('Wi-Fi'), style: style),
          _style(elevation: 6),
          ExpressiveListTile,
        ),
        isTrue,
      );
    });

    testWidgets("a palette swatch takes a style's icon size", (tester) async {
      await tester.pumpWidget(
        _app(
          const ExpressivePaletteSwatch(
            RawNamedPalette(
              id: 'baseline',
              label: 'Baseline',
              swatches: [Color(0xFF6750A4), Color(0xFFFEF7FF)],
              darkSwatches: [Color(0xFFD0BCFF), Color(0xFF141218)],
            ),
            style: ExpressiveComponentThemeData(
              iconSize: WidgetStatePropertyAll(40),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ExpressivePaletteSwatch)),
        const Size.square(40),
      );
    });

    testWidgets("a toggle group's outer corners take its corners", (
      tester,
    ) async {
      expect(
        await _drawsDifferently(
          tester,
          (style) => ExpressiveToggleGroup<int>(
            segments: const [
              ExpressiveButtonSegment(0, Text('Day')),
              ExpressiveButtonSegment(1, Text('Week')),
            ],
            value: 0,
            onChanged: (_) {},
            style: style,
          ),
          _square,
          ExpressiveToggleGroup<int>,
        ),
        isTrue,
      );
    });

    testWidgets("a list section's outer corners take its corners and radius", (
      tester,
    ) async {
      Widget section(ExpressiveComponentThemeData? style) =>
          ExpressiveListSection(
            style: style,
            children: const [
              ExpressiveListTile(title: Text('Wi-Fi')),
              ExpressiveListTile(title: Text('Bluetooth')),
            ],
          );
      expect(
        await _drawsDifferently(
          tester,
          section,
          _square,
          ExpressiveListSection,
        ),
        isTrue,
      );
      expect(
        await _drawsDifferently(
          tester,
          section,
          const ExpressiveComponentThemeData(
            borderRadius: WidgetStatePropertyAll(
              BorderRadius.all(Radius.circular(4)),
            ),
          ),
          ExpressiveListSection,
        ),
        isTrue,
      );
    });

    testWidgets("a list section's chosen row keeps the section's corners", (
      tester,
    ) async {
      const chosen = Key('chosen');
      await tester.pumpWidget(
        _app(
          ExpressiveListSection(
            style: _square,
            children: [
              ExpressiveListTile.selectable(
                key: chosen,
                title: const Text('Wi-Fi'),
                selected: true,
                onTap: () {},
              ),
              const ExpressiveListTile(title: Text('Bluetooth')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final im = await _image(tester, find.byKey(chosen));
      final h = tester.getSize(find.byKey(chosen)).height.round();
      int at(int x, int y) => ((im.y0 + y) * im.width + im.x0 + x) * 4;
      final mid = at(2, h ~/ 2);
      final fill = Color.fromARGB(
        255,
        im.px[mid],
        im.px[mid + 1],
        im.px[mid + 2],
      );
      // Square corners: the chosen row's fill reaches its very corner.
      expect(_near(im.px, at(0, 0), fill), isTrue);
    });

    testWidgets('a stat and a section header cast their elevation', (
      tester,
    ) async {
      expect(
        await _drawsDifferently(
          tester,
          (style) => ExpressiveStat(
            label: const Text('Steps'),
            value: 8400,
            style: style,
          ),
          _style(elevation: 6),
          ExpressiveStat,
        ),
        isTrue,
      );
      expect(
        await _drawsDifferently(
          tester,
          (style) =>
              ExpressiveSectionHeader(const Text('Recent'), style: style),
          _style(elevation: 6),
          ExpressiveSectionHeader,
        ),
        isTrue,
      );
    });

    testWidgets("a calendar's days take its corners", (tester) async {
      expect(
        await _drawsDifferently(
          tester,
          (style) => ExpressiveCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            value: DateTime(2026, 3, 12),
            currentDate: DateTime(2026, 3, 10),
            onChanged: (_) {},
            style: style,
          ),
          _square,
          ExpressiveCalendar,
        ),
        isTrue,
      );
    });

    testWidgets("a list section takes a style's padding", (tester) async {
      Widget section(ExpressiveComponentThemeData? style) =>
          ExpressiveListSection(
            style: style,
            children: const [ExpressiveListTile(title: Text('Wi-Fi'))],
          );
      await tester.pumpWidget(_app(section(null)));
      await tester.pumpAndSettle();
      final own = tester.getSize(find.byType(ExpressiveListSection));
      await tester.pumpWidget(
        _app(
          section(
            const ExpressiveComponentThemeData(
              padding: WidgetStatePropertyAll(EdgeInsets.all(12)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ExpressiveListSection)).height,
        own.height + 24,
      );
    });

    testWidgets("a scaffold takes a style's padding, at the start in RTL", (
      tester,
    ) async {
      const body = Key('body');
      Future<Rect> place(TextDirection direction) async {
        await tester.pumpWidget(
          _app(
            const SizedBox(
              height: 400,
              child: ExpressiveScaffold(
                style: ExpressiveComponentThemeData(
                  padding: WidgetStatePropertyAll(
                    EdgeInsetsDirectional.only(start: 40, top: 8),
                  ),
                ),
                body: SizedBox(key: body, width: 10, height: 10),
              ),
            ),
            direction: direction,
          ),
        );
        await tester.pumpAndSettle();
        final screen = tester.getRect(find.byType(ExpressiveScaffold));
        return tester.getRect(find.byKey(body)).shift(-screen.topLeft);
      }

      expect((await place(TextDirection.ltr)).left, 40);
      final rtl = await place(TextDirection.rtl);
      final width = tester.getSize(find.byType(ExpressiveScaffold)).width;
      expect(rtl.right, width - 40);
    });
  });

  group('a text field', () {
    Finder face() => find
        .descendant(
          of: find.byType(ExpressiveTextField),
          // The field's container, its private layout widget.
          matching: find.byWidgetPredicate(
            (w) => '${w.runtimeType}' == '_FieldLayout',
          ),
        )
        .first;

    testWidgets('takes its own size, below its 56 px least', (tester) async {
      await tester.pumpWidget(
        _app(ExpressiveTextField(style: _style(fixed: const Size(240, 40)))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(face()), const Size(240, 40));
    });

    testWidgets('keeps inside its most width', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveTextField(
            labelText: 'Name',
            style: _style(maximum: const Size(200, double.infinity)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(face()).width, 200);
    });

    testWidgets('holds its own size in RTL, at the start', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveTextField(style: _style(fixed: const Size(240, 40))),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(face()), const Size(240, 40));
      expect(
        tester.getTopRight(face()).dx,
        tester.getTopRight(find.byType(SizedBox).first).dx,
      );
    });

    testWidgets('casts its elevation and its shadows', (tester) async {
      Future<Uint8List> drawn(ExpressiveComponentThemeData? style) async {
        await tester.pumpWidget(
          _app(
            Padding(
              padding: const EdgeInsets.all(16),
              child: ExpressiveTextField(labelText: 'Name', style: style),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return _pixels(tester, find.byType(ExpressiveTextField));
      }

      final flat = await drawn(null);
      expect(await drawn(_style(elevation: 6)), isNot(flat));
      expect(
        await drawn(
          _style(
            shadows: const [
              BoxShadow(color: Color(0xFF00FF00), offset: Offset(0, 4)),
            ],
          ),
        ),
        isNot(flat),
      );
    });
  });

  group('disabled under a plain side', () {
    for (final brightness in Brightness.values) {
      final t = ExpressiveThemeData.baseline(brightness);
      final plain = ExpressiveComponentThemeData(
        side: WidgetStatePropertyAll(
          BorderSide(color: t.colors.outline, width: 2),
        ),
      );
      final cases = <(String, Widget Function(bool enabled), double, bool)>[
        (
          'a checkbox',
          (on) => ExpressiveCheckbox(
            value: false,
            semanticLabel: 'Post',
            onChanged: on ? _noop : null,
            style: plain,
          ),
          .5,
          false,
        ),
        (
          'a radio',
          (on) => ExpressiveRadio(
            selected: false,
            semanticLabel: 'Daily',
            onPressed: on ? () {} : null,
            style: plain,
          ),
          .5,
          false,
        ),
        (
          'a switch',
          (on) => ExpressiveSwitch(
            value: false,
            semanticLabel: 'Quiet',
            onChanged: on ? _noop : null,
            style: plain,
          ),
          .5,
          false,
        ),
        (
          'an outlined button',
          (on) => ExpressiveOutlinedButton(
            onPressed: on ? () {} : null,
            style: plain,
            child: const Text('Cancel'),
          ),
          .5,
          false,
        ),
        (
          'a chip',
          (on) => ExpressiveChip(
            const Text('Open'),
            selected: false,
            enabled: on,
            onPressed: () {},
            style: plain,
          ),
          .5,
          false,
        ),
        (
          'a toggle segment',
          (on) => ExpressiveToggleGroup<int>(
            segments: const [
              ExpressiveButtonSegment(0, Text('Bold')),
              ExpressiveButtonSegment(1, Text('Italic')),
            ],
            value: 0,
            onChanged: on ? _noop : null,
            style: plain,
          ),
          .75,
          false,
        ),
        (
          'an outlined field',
          (on) => SizedBox(
            width: 200,
            child: ExpressiveTextField(
              kind: ExpressiveTextFieldKind.outlined,
              hintText: 'example.com',
              enabled: on,
              style: plain,
            ),
          ),
          .5,
          false,
        ),
        (
          'a filled field',
          (on) => SizedBox(
            width: 200,
            child: ExpressiveTextField(
              hintText: 'example.com',
              enabled: on,
              style: plain,
            ),
          ),
          .5,
          true,
        ),
      ];
      for (final (name, make, at, fromBottom) in cases) {
        testWidgets('${brightness.name}: $name disabled is quieter than '
            'its enabled neighbour', (tester) async {
          const live = Key('live'), off = Key('off');
          await tester.pumpWidget(
            ExpressiveApp(
              debugShowCheckedModeBanner: false,
              theme: t,
              darkTheme: t,
              brightness: brightness,
              home: Align(
                alignment: AlignmentDirectional.topStart,
                child: RepaintBoundary(
                  child: ColoredBox(
                    color: t.colors.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 16,
                        children: [
                          KeyedSubtree(key: live, child: make(true)),
                          KeyedSubtree(key: off, child: make(false)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final enabled = await _edgeContrast(
            tester,
            find.byKey(live),
            t.colors.surface,
            at: at,
            fromBottom: fromBottom,
          );
          final disabled = await _edgeContrast(
            tester,
            find.byKey(off),
            t.colors.surface,
            at: at,
            fromBottom: fromBottom,
          );
          // Drawn, and quieter than the live one beside it.
          expect(disabled, greaterThan(1.0));
          expect(disabled, lessThan(enabled));
        });
      }
    }
  });
}
