// Under a round theme, what lies flush in a box takes the box's corners: a
// dialog's strip of actions, a sheet's close cell, a toast's cells, a field's
// end, a picture in its frame or at a card's edge. Drawn square, it covered
// the box's rule there and stood out past the corner.
//
// Each box is drawn again from its own painters, without what stands in it:
// from the middle of its rule outward the two pictures must be the same, and
// just inside the rule the flush part must reach into the corner.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _shot = Key('shot');
const double _scale = 4;
const _picture = Color(0xFF00A0A0);

typedef _Pixels = ({ByteData bytes, int width, int height});

enum _Corner {
  topLeft(-1, -1),
  topRight(1, -1),
  bottomLeft(-1, 1),
  bottomRight(1, 1);

  const _Corner(this.x, this.y);

  final int x;
  final int y;

  Offset of(Rect r) => r.center + Offset(x * r.width / 2, y * r.height / 2);
}

const _right = {_Corner.topRight, _Corner.bottomRight};
const _left = {_Corner.topLeft, _Corner.bottomLeft};
const _top = {_Corner.topLeft, _Corner.topRight};
const _bottom = {_Corner.bottomLeft, _Corner.bottomRight};
final Set<_Corner> _all = _Corner.values.toSet();

// A box on a page, with a part flush in it.
class _Case {
  const _Case(
    this.name,
    this.part, {
    required this.box,
    required this.fill,
    required this.corners,
    this.open,
    this.press,
  });

  final String name;
  final Widget part;

  // Brings the box up, when it isn't on the page at once.
  final Future<void> Function(WidgetTester tester)? open;

  // What is held down while the picture is taken.
  final Finder Function()? press;

  final Finder Function() box;

  // The flush part's colour, and the corners of the box it lies in.
  final Color Function(BrutalThemeData theme) fill;
  final Set<_Corner> corners;
}

// The outermost surface in a [type].
Finder _boxOf(Type type) => find
    .descendant(of: find.byType(type), matching: find.byType(BrutalSurface))
    .first;

// The outermost surface round [words].
Finder _boxRound(String words) => find
    .ancestor(of: find.text(words), matching: find.byType(BrutalSurface))
    .last;

// A button that brings up what [show] shows.
Widget _opener(void Function(BuildContext context) show) => Builder(
  builder: (context) =>
      BrutalButton(onPressed: () => show(context), child: const Text('Open')),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

final DateTime _day = DateTime(2026, 6, 12);

List<_Case> _cases(ImageProvider picture) => [
  for (final (name, actions) in [
    ("a dialog's one action", 1),
    ("a dialog's last action of two", 2),
  ])
    _Case(
      name,
      _opener(
        (context) => showBrutalDialog<void>(
          context: context,
          builder: (_) => BrutalDialog(
            title: const Text('Draft details'),
            actions: [
              if (actions == 2)
                BrutalDialogAction(label: const Text('Back'), onPressed: () {}),
              BrutalDialogAction(
                label: const Text('Done'),
                isDefaultAction: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
      open: _open,
      box: () => _boxOf(BrutalDialog),
      fill: (t) => t.colors.signal,
      corners: actions == 1 ? _bottom : {_Corner.bottomRight},
    ),
  _Case(
    "a dialog's held action",
    _opener(
      (context) => showBrutalDialog<void>(
        context: context,
        builder: (_) => BrutalDialog(
          title: const Text('Draft details'),
          actions: [
            BrutalDialogAction(label: const Text('Done'), onPressed: () {}),
          ],
        ),
      ),
    ),
    open: _open,
    press: () => find.text('Done'),
    box: () => _boxOf(BrutalDialog),
    fill: (t) => t.colors.foreground,
    corners: _bottom,
  ),
  _Case(
    "a sheet's held close cell",
    _opener(
      (context) => showBrutalSheet<void>(
        context: context,
        builder: (_) => BrutalSheet(
          title: const Text('Filter'),
          onClose: () {},
          child: const Text('Tonight'),
        ),
      ),
    ),
    open: _open,
    press: () => find.bySemanticsLabel('Close'),
    box: () => _boxOf(BrutalSheet),
    fill: (t) => t.colors.foreground,
    corners: const {_Corner.topRight},
  ),
  _Case(
    'the screen in a sheet page',
    _opener(
      (context) => Navigator.of(context).push(
        const BrutalSheetPage<void>(
          child: ColoredBox(
            color: _picture,
            child: SizedBox.expand(key: Key('screen')),
          ),
        ).createRoute(context),
      ),
    ),
    open: _open,
    box: () => find
        .ancestor(
          of: find.byKey(const Key('screen')),
          matching: find.byType(BrutalSurface),
        )
        .last,
    fill: (_) => _picture,
    corners: _all,
  ),
  for (final (name, row, corners) in [
    ("an action sheet's first row, held", 'Transfer', _top),
    ("an action sheet's last row, held", 'Give back', _bottom),
  ])
    _Case(
      name,
      _opener(
        (context) => showBrutalActionSheet<int>(
          context: context,
          title: 'This ticket',
          actions: const [
            BrutalSheetAction(label: Text('Transfer'), value: 0),
            BrutalSheetAction(label: Text('Give back'), value: 1),
          ],
        ),
      ),
      open: _open,
      press: () => find.text(row),
      box: () => find
          .descendant(
            of: find.byType(BrutalSheet),
            matching: find.ancestor(
              of: find.text(row),
              matching: find.byType(BrutalSurface),
            ),
          )
          .at(1),
      fill: (t) => t.colors.foreground,
      corners: corners,
    ),
  _Case(
    "a toast's held close cell",
    _opener((context) => showBrutalToast(context, 'Saved', persist: true)),
    open: _open,
    press: () => find.bySemanticsLabel('Close'),
    box: () => _boxRound('Saved'),
    fill: (t) => t.colors.foreground,
    corners: _right,
  ),
  _Case(
    'a picture at the edges of a card',
    const SizedBox(
      width: 200,
      height: 120,
      child: BrutalBlock(
        padding: EdgeInsets.zero,
        child: ColoredBox(color: _picture, child: SizedBox.expand()),
      ),
    ),
    box: () => _boxOf(BrutalBlock),
    fill: (_) => _picture,
    corners: _all,
  ),
  _Case(
    'a picture at the edges of a card that can be pressed',
    SizedBox(
      width: 200,
      height: 120,
      child: BrutalBlock(
        padding: EdgeInsets.zero,
        onTap: () {},
        semanticLabel: 'Hall 4',
        child: const ColoredBox(color: _picture, child: SizedBox.expand()),
      ),
    ),
    box: () => _boxOf(BrutalBlock),
    fill: (_) => _picture,
    corners: _all,
  ),
  _Case(
    'a picture at the edges of a popover',
    BrutalPopover(
      style: const BrutalStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      ),
      builder: (context, toggle, _) =>
          BrutalButton(onPressed: toggle, child: const Text('Open')),
      content: (_, _) => const ColoredBox(
        color: _picture,
        child: SizedBox(key: Key('content'), width: 200, height: 100),
      ),
    ),
    open: _open,
    box: () => find
        .ancestor(
          of: find.byKey(const Key('content')),
          matching: find.byType(BrutalSurface),
        )
        .last,
    fill: (_) => _picture,
    corners: _all,
  ),
  _Case(
    'a picture in its frame',
    SizedBox(
      width: 200,
      child: BrutalMedia(image: picture, semanticLabel: 'The hall'),
    ),
    box: () => _boxOf(BrutalMedia),
    fill: (_) => _picture,
    corners: _all,
  ),
  _Case(
    "an avatar's picture",
    BrutalAvatar(name: 'Ana Lee', image: picture, size: 64),
    box: () => _boxOf(BrutalAvatar),
    fill: (_) => _picture,
    corners: _all,
  ),
  _Case(
    "an input group's cell after the entry",
    const SizedBox(width: 240, child: BrutalInputGroup(after: 'kg')),
    box: () => _boxOf(BrutalInputGroup),
    fill: (t) => t.colors.paper,
    corners: _right,
  ),
  _Case(
    "an input group's cell before the entry",
    const SizedBox(width: 240, child: BrutalInputGroup(before: 'https://')),
    box: () => _boxOf(BrutalInputGroup),
    fill: (t) => t.colors.paper,
    corners: _left,
  ),
  _Case(
    "a select's held chevron cell",
    SizedBox(
      width: 240,
      child: BrutalSelect<int>(
        items: const [BrutalSelectItem(value: 0, label: Text('A4'))],
        value: 0,
        onChanged: (_) {},
      ),
    ),
    press: () => find.text('A4'),
    box: () => _boxOf(BrutalSelect<int>),
    fill: (t) => t.colors.foreground,
    corners: _right,
  ),
  _Case(
    "a date and time field's held calendar cell",
    SizedBox(
      width: 320,
      child: BrutalDateTimePicker(
        value: _day,
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        currentDate: _day,
      ),
    ),
    press: () => find
        .descendant(
          of: find.byType(BrutalDateTimePicker),
          matching: find.byType(RawButton),
        )
        .last,
    box: () => _boxOf(BrutalDateTimePicker),
    fill: (t) => t.colors.foreground,
    corners: _right,
  ),
  for (final (name, width, scale) in const <(String, double, double)>[
    ("a date field's held calendar cell", 240, 1),
    ("a date field's held calendar cell beside a date on two lines", 180, 2),
  ])
    _Case(
      name,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: SizedBox(
            width: width,
            child: BrutalDatePicker(
              value: _day,
              onChanged: (_) {},
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              currentDate: _day,
            ),
          ),
        ),
      ),
      press: () => find.byType(BrutalDatePicker),
      box: () => _boxOf(BrutalDatePicker),
      fill: (t) => t.colors.foreground,
      corners: _right,
    ),
  _Case(
    "a date range field's held calendar cell",
    SizedBox(
      width: 240,
      child: BrutalDateRangePicker(
        value: null,
        hintText: 'Any dates',
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        currentDate: _day,
      ),
    ),
    press: () => find.byType(BrutalDateRangePicker),
    box: () => _boxOf(BrutalDateRangePicker),
    fill: (t) => t.colors.foreground,
    corners: _right,
  ),
  _Case(
    "a tag's held cross",
    SizedBox(
      width: 260,
      child: BrutalTagInput<String>(
        values: const ['Work'],
        displayStringForOption: (v) => v,
        onChanged: (_) {},
      ),
    ),
    press: () => find.bySemanticsLabel(RegExp(r'Work$')).last,
    box: () => find
        .ancestor(of: find.text('Work'), matching: find.byType(BrutalSurface))
        .first,
    fill: (t) => t.colors.foreground,
    corners: _right,
  ),
];

Future<_Pixels> _pixels(WidgetTester tester, ui.Image image) async {
  final bytes = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  final shot = (bytes: bytes!, width: image.width, height: image.height);
  image.dispose();
  return shot;
}

Color _at(_Pixels shot, int x, int y) {
  final i = (y * shot.width + x) * 4;
  return Color.fromARGB(
    shot.bytes.getUint8(i + 3),
    shot.bytes.getUint8(i),
    shot.bytes.getUint8(i + 1),
    shot.bytes.getUint8(i + 2),
  );
}

double _apart(Color a, Color b) =>
    math.max((a.r - b.r).abs(), math.max((a.g - b.g).abs(), (a.b - b.b).abs()));

String _hex(Color c) => c.toARGB32().toRadixString(16);

void _check(
  _Case it,
  _Pixels scene,
  _Pixels bare,
  Rect rect,
  double radius,
  BrutalThemeData theme,
) {
  final rule = theme.borderWidth;
  final outer = RRect.fromRectAndRadius(
    rect,
    Radius.circular(radius),
  ).scaleRadii();
  // The rule's outer half, less a pixel's edge, and all outside it.
  final kept = outer.deflate(rule / 2 - 0.5 / _scale);
  final reach = outer.tlRadiusX + rule;
  for (final corner in _Corner.values) {
    final tip = corner.of(rect);
    var wrong = 0;
    String? first;
    for (var i = 0.5; i < reach * _scale; i++) {
      for (var j = 0.5; j < reach * _scale; j++) {
        final at = tip - Offset(corner.x * i, corner.y * j) / _scale;
        if (kept.contains(at)) continue;
        final x = (at.dx * _scale).floor();
        final y = (at.dy * _scale).floor();
        final drawn = _at(scene, x, y);
        final own = _at(bare, x, y);
        if (_apart(drawn, own) <= 0.06) continue;
        wrong++;
        first ??= '${at - tip}: ${_hex(drawn)}, the box alone ${_hex(own)}';
      }
    }
    expect(wrong, 0, reason: '${corner.name}: pixels over the box, $first');
  }
  // Just inside the rule, on the corner's diagonal.
  final r = outer.tlRadiusX;
  final step = r > rule ? r - (r - rule - 1.25) * math.sqrt1_2 : rule + 1.25;
  for (final corner in it.corners) {
    final at = corner.of(rect) - Offset(corner.x * step, corner.y * step);
    final drawn = _at(
      scene,
      (at.dx * _scale).floor(),
      (at.dy * _scale).floor(),
    );
    expect(
      _apart(drawn, it.fill(theme)),
      lessThanOrEqualTo(0.06),
      reason:
          '${corner.name}: ${_hex(drawn)} just inside the rule, not the '
          "part's ${_hex(it.fill(theme))}",
    );
  }
}

void main() {
  late ui.Image square;
  setUpAll(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawPaint(Paint()..color = _picture);
    final picture = recorder.endRecording();
    square = await picture.toImage(16, 9);
    picture.dispose();
  });

  tearDownAll(() => square.dispose());

  final names = [for (final it in _cases(const _Still(null))) it.name];
  for (final (index, name) in names.indexed) {
    testWidgets("$name takes the box's corners", (tester) async {
      tester.view.physicalSize = const Size(800, 600) * _scale;
      tester.view.devicePixelRatio = _scale;
      addTearDown(tester.view.reset);
      final it = _cases(_Still(square))[index];
      for (final brightness in Brightness.values) {
        for (final radius in const <double>[0, 6, 16]) {
          final plain = brightness == Brightness.light
              ? BrutalThemeData.light()
              : BrutalThemeData.dark();
          final theme = radius == 0
              ? plain
              : plain.copyWith(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(radius),
                  ),
                );
          await tester.pumpWidget(
            RepaintBoundary(
              key: _shot,
              child: BrutalApp(
                key: UniqueKey(),
                theme: theme,
                darkTheme: theme,
                builder: (context, child) => BrutalToaster(child: child!),
                home: Center(child: it.part),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await it.open?.call(tester);
          final press = it.press;
          final held = press == null
              ? null
              : await tester.startGesture(tester.getCenter(press()));
          await tester.pumpAndSettle();

          final box = it.box();
          final paint = tester.renderObject<RenderCustomPaint>(
            find.descendant(of: box, matching: find.byType(CustomPaint)).first,
          );
          final rect = paint.localToGlobal(Offset.zero) & paint.size;
          // The box and a little of what is round it.
          final view = Rect.fromLTRB(
            (rect.left - 8).floorToDouble(),
            (rect.top - 8).floorToDouble(),
            (rect.right + 8).ceilToDouble(),
            (rect.bottom + 8).ceilToDouble(),
          );
          final inView = rect.shift(-view.topLeft);
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(_shot),
          );
          final scene = await _pixels(
            tester,
            (await tester.runAsync(
              () => (boundary.debugLayer! as OffsetLayer).toImage(
                view,
                pixelRatio: _scale,
              ),
            ))!,
          );
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder)
            ..drawColor(
              _at(
                scene,
                ((inView.left - 3) * _scale).floor(),
                (inView.center.dy * _scale).floor(),
              ),
              BlendMode.src,
            )
            ..scale(_scale)
            ..translate(inView.left, inView.top);
          paint.painter?.paint(canvas, paint.size);
          paint.foregroundPainter?.paint(canvas, paint.size);
          final picture = recorder.endRecording();
          final bare = await _pixels(
            tester,
            (await tester.runAsync(
              () => picture.toImage(scene.width, scene.height),
            ))!,
          );
          picture.dispose();

          try {
            _check(it, scene, bare, inView, radius, theme);
          } on TestFailure catch (e) {
            fail('corner $radius, ${brightness.name}\n${e.message}');
          }
          await held?.cancel();
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        }
      }
      imageCache
        ..clear()
        ..clearLiveImages();
    });
  }
}

// A picture that is there at once.
class _Still extends ImageProvider<_Still> {
  const _Still(this.image);

  final ui.Image? image;

  @override
  Future<_Still> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Still key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image!.clone())),
      );
}
