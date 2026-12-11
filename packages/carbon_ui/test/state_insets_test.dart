// The state surfaces of Round A's parts (accordion headings, group rows,
// toolbar items) stand clear of what they hold: under a pointer, the
// keyboard's focus and a press, the lit surface leaves the same room before
// the content as after it (a row's plate spanning its row aside), never none,
// and the content keeps its place.
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

class ReadQuestions extends StatelessWidget {
  const ReadQuestions({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: CarbonAccordion(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            CarbonDisclosure(
              value: title,
              title: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CarbonCheckboxOptions<String>(
          legendText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: const ['Orders', 'Messages', 'Offers'],
          labelOf: (option) => option,
          selectAllLabel: 'All alerts',
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${[
                  for (final option in const ['Orders', 'Messages', 'Offers'])
                    if (alerts.contains(option)) option,
                ].join(', ')}',
        ),
      ],
    ),
  );
}

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CarbonToolbar(
        semanticLabel: 'Text formatting',
        children: [
          CarbonIconButton(
            icon: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          CarbonIconButton(
            icon: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          CarbonIconButton(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          CarbonButton.text(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}

final _stage = GlobalKey();
final _scene = GlobalKey();

Future<void> _fonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final name = family['family'] as String;
    for (final as in {
      name,
      if (!name.startsWith('packages/')) 'packages/carbon_ui/$name',
    }) {
      final loader = FontLoader(as);
      for (final font
          in (family['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }
}

// The stage at its logical size, as RGBA.
Future<(ByteData, int, int)> _shot(WidgetTester t) async {
  final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_stage));
  return (await t.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    final size = (image.width, image.height);
    image.dispose();
    return (bytes!, size.$1, size.$2);
  }))!;
}

int _at(ByteData b, int w, int x, int y, int c) =>
    b.getUint8((y * w + x) * 4 + c);

int _dist(ByteData a, ByteData b, int w, int x, int y) =>
    (_at(a, w, x, y, 0) - _at(b, w, x, y, 0)).abs() +
    (_at(a, w, x, y, 1) - _at(b, w, x, y, 1)).abs() +
    (_at(a, w, x, y, 2) - _at(b, w, x, y, 2)).abs();

// What a state lit: the box round the pixels it changed to its main colour
// (the plate, the ring, the block), leaving out a cast shadow and the
// content's own changes.
Rect? _changed((ByteData, int, int) rest, (ByteData, int, int) lit) {
  final (a, w, h) = rest;
  final (b, _, _) = lit;
  final counts = <int, int>{};
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (_dist(a, b, w, x, y) <= 24) continue;
      final k =
          (_at(b, w, x, y, 0) >> 3) << 10 |
          (_at(b, w, x, y, 1) >> 3) << 5 |
          (_at(b, w, x, y, 2) >> 3);
      counts[k] = (counts[k] ?? 0) + 1;
    }
  }
  if (counts.isEmpty) return null;
  final k = counts.entries.reduce((p, q) => q.value > p.value ? q : p).key;
  final main = [
    (k >> 10 & 31) * 8 + 4,
    (k >> 5 & 31) * 8 + 4,
    (k & 31) * 8 + 4,
  ];
  int? l, t, r, bo;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (_dist(a, b, w, x, y) <= 24) continue;
      final d =
          (_at(b, w, x, y, 0) - main[0]).abs() +
          (_at(b, w, x, y, 1) - main[1]).abs() +
          (_at(b, w, x, y, 2) - main[2]).abs();
      if (d > 90) continue;
      l = l == null || x < l ? x : l;
      r = r == null || x > r ? x : r;
      t ??= y;
      bo = y;
    }
  }
  return Rect.fromLTRB(l!.toDouble(), t!.toDouble(), r! + 1.0, bo! + 1.0);
}

// The ink inside [box] on the rows of [band], at rest, against the ground
// just outside the box on each row: where what is drawn there starts and
// ends across it.
(double, double)? _inkIn(
  (ByteData, int, int) rest,
  Rect box,
  Rect band, {
  int inset = 0,
}) {
  final (a, w, h) = rest;
  final y0 = (box.top > band.top ? box.top : band.top).ceil();
  final y1 = (box.bottom < band.bottom ? box.bottom : band.bottom).floor();
  final x0 = (box.left.floor() + inset).clamp(0, w - 1);
  final x1 = (box.right.ceil() - inset).clamp(0, w);
  int? first, last;
  for (var y = y0.clamp(0, h); y < y1.clamp(0, h); y++) {
    final gl = (x0 - 2).clamp(0, w - 1), gr = (x1 + 1).clamp(0, w - 1);
    for (var x = x0; x < x1; x++) {
      var dl = 0, dr = 0;
      for (var c = 0; c < 3; c++) {
        dl += (_at(a, w, x, y, c) - _at(a, w, gl, y, c)).abs();
        dr += (_at(a, w, x, y, c) - _at(a, w, gr, y, c)).abs();
      }
      if ((dl < dr ? dl : dr) <= 48) continue;
      first = first == null || x < first ? x : first;
      last = last == null || x > last ? x : last;
    }
  }
  return first == null ? null : (first.toDouble(), last! + 1.0);
}

// Where the content's ink starts and ends across the row: an accordion
// heading's title and the small glyphs on its line (a chevron, a bead), a
// group row's box and words, a toolbar item's glyph.
(double, double) _content(
  WidgetTester t,
  (ByteData, int, int) rest,
  String part,
  Finder target,
  Rect at,
) {
  // A toolbar item's glyph by its box: an italic letter's ink leans.
  if (part == 'toolbar') {
    final glyphs = find.descendant(
      of: target,
      matching: find.byWidgetPredicate((w) => w is Icon || w is RichText),
    );
    final box = glyphs.evaluate().isEmpty ? at : t.getRect(glyphs.first);
    return (box.left, box.right);
  }
  final boxes = <Rect>[at];
  if (part == 'group') {
    Rect? mark;
    for (final e in find.byWidgetPredicate((w) {
      final name = w.runtimeType.toString();
      return name.endsWith('Checkbox') && !name.startsWith('Raw');
    }).evaluate()) {
      final r = t.getRect(find.byElementPredicate((x) => x == e));
      if (r.top > at.center.dy || r.bottom < at.center.dy) continue;
      if (mark == null || r.width < mark.width) mark = r;
    }
    if (mark != null) boxes.add(mark);
  } else {
    for (final e in t.allElements) {
      final r = e.renderObject;
      if (r is! RenderBox || !r.hasSize || !r.attached) continue;
      final drawn =
          r is RenderParagraph ||
          r is RenderCustomPaint ||
          r is RenderDecoratedBox ||
          r is RenderImage ||
          r is RenderPhysicalShape;
      if (!drawn || r.size.width > 48 || r.size.height > 48) continue;
      final box = r.localToGlobal(Offset.zero) & r.size;
      if (box.bottom < at.top || box.top > at.bottom) continue;
      boxes.add(box);
    }
  }
  double? first, last;
  for (final (i, box) in boxes.indexed) {
    final ink = _inkIn(rest, box, at, inset: i == 0 ? 0 : 1);
    if (ink == null) continue;
    first = first == null || ink.$1 < first ? ink.$1 : first;
    last = last == null || ink.$2 > last ? ink.$2 : last;
  }
  return (first ?? at.left, last ?? at.right);
}

Future<void> _pump(
  WidgetTester t,
  Widget body,
  Brightness mode,
  TextDirection dir, {
  double scale = 1,
}) async {
  t.view.physicalSize = Size(600, scale > 1 ? 1100 : 600) * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final previous = FocusManager.instance.highlightStrategy;
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(() => FocusManager.instance.highlightStrategy = previous);
  await t.pumpWidget(
    RepaintBoundary(
      key: _stage,
      child: CarbonApp(
        debugShowCheckedModeBanner: false,
        brightness: mode,
        builder: (context, page) => MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: Directionality(textDirection: dir, child: page!),
        ),
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: KeyedSubtree(
              key: _scene,
              child: KeyedSubtree(key: UniqueKey(), child: body),
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<TestGesture> _hover(WidgetTester t, Finder f) async {
  final g = await t.createGesture(kind: PointerDeviceKind.mouse);
  await g.addPointer(location: t.getCenter(f.first));
  await t.pumpAndSettle();
  return g;
}

Future<TestGesture> _press(WidgetTester t, Finder f) async {
  final g = await t.startGesture(t.getCenter(f.first));
  // The press shows after kPressTimeout in a scroll view; a second frame lets
  // a face that eases into its press get there.
  await t.pump(const Duration(milliseconds: 150));
  await t.pump(const Duration(milliseconds: 400));
  return g;
}

bool _holds(WidgetTester t, Finder f) {
  final at = FocusManager.instance.primaryFocus?.context;
  if (at == null) return false;
  final target = t.element(f.first);
  if (target == at) return true;
  var found = false;
  target.visitAncestorElements((e) => !(found = e == at));
  if (found) return true;
  (at as Element).visitAncestorElements((e) => !(found = e == target));
  return found;
}

// The keyboard's way there: Tab into the part, then its arrows.
Future<void> _focus(
  WidgetTester t,
  String part,
  Finder f,
  TextDirection dir,
) async {
  Future<void> key(LogicalKeyboardKey k) async {
    await t.sendKeyEvent(k);
    await t.pumpAndSettle();
  }

  await key(LogicalKeyboardKey.tab);
  for (var i = 0; i < 8 && !_holds(t, f); i++) {
    if (part == 'accordion') {
      await key(LogicalKeyboardKey.arrowDown);
    } else if (part == 'toolbar') {
      await key(
        dir == TextDirection.rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight,
      );
    } else {
      await key(LogicalKeyboardKey.tab);
    }
  }
  if (!_holds(t, f)) throw StateError('focus did not reach $part');
}

typedef _Part = (String, Widget Function(), Finder Function());

final _parts = <_Part>[
  (
    'accordion',
    () => const ReadQuestions(),
    () => find.textContaining(
      RegExp(r'^Returns$', caseSensitive: false),
      findRichText: true,
    ),
  ),
  ('group', () => const ChooseAlerts(), () => find.text('Messages')),
  (
    'toolbar',
    () => const FormatNote(),
    () => find.bySemanticsLabel(RegExp('^Italic')),
  ),
];

void _expectClear(
  WidgetTester t,
  String part,
  Finder target,
  String what,
  (ByteData, int, int) rest,
  (ByteData, int, int) lit,
  Rect at,
  (double, double) ink,
  TextDirection dir,
) {
  final surface = _changed(rest, lit);
  // The content where the lit state draws it: a lift carries it along.
  final content = t.getRect(target.first);
  final dx = content.left - at.left;
  // No surface round the content (the state is drawn on the mark alone, or
  // not at all): nothing to measure.
  if (surface == null ||
      !surface.inflate(.5).contains(content.topLeft) ||
      !surface.inflate(.5).contains(content.bottomRight)) {
    return;
  }
  final (first, last) = (ink.$1 + dx, ink.$2 + dx);
  final rtl = dir == TextDirection.rtl;
  final before = rtl ? surface.right - last : first - surface.left;
  final after = rtl ? first - surface.left : surface.right - last;
  debugPrint(
    'INSET $what: before ${before.toStringAsFixed(1)}, '
    'after ${after.toStringAsFixed(1)}',
  );
  expect(
    before,
    greaterThanOrEqualTo(4),
    reason: '$what: room before the content',
  );
  // A plate spanning its whole row leaves the rest of the row after the words.
  // Otherwise the room after matches the room before, give or take an icon's
  // own side margin.
  if (after < 40) {
    expect(
      after,
      greaterThanOrEqualTo(4),
      reason: '$what: room after the content',
    );
    expect(
      (before - after).abs(),
      lessThanOrEqualTo(4),
      reason:
          '$what: before ${before.toStringAsFixed(1)}, after ${after.toStringAsFixed(1)}',
    );
  }
}

void main() {
  setUpAll(_fonts);
  for (final (part, build, target) in _parts) {
    for (final (mode, b, dir, scale) in const [
      ('day', Brightness.light, TextDirection.ltr, 1.0),
      ('night', Brightness.dark, TextDirection.ltr, 1.0),
      ('day rtl', Brightness.light, TextDirection.rtl, 1.0),
      ('night rtl', Brightness.dark, TextDirection.rtl, 1.0),
      ('200%', Brightness.light, TextDirection.ltr, 2.0),
    ]) {
      testWidgets('$part: room round the content in every state ($mode)', (
        t,
      ) async {
        await _pump(t, build(), b, dir, scale: scale);
        final rest = await _shot(t);
        final at = t.getRect(target().first);
        final ink = _content(t, rest, part, target(), at);
        final view = t.view.devicePixelRatio;
        expect(view, 2);
        await _focus(t, part, target(), dir);
        _expectClear(
          t,
          part,
          target(),
          '$part focus ($mode)',
          rest,
          await _shot(t),
          at,
          ink,
          dir,
        );
        await _pump(t, build(), b, dir, scale: scale);
        final mouse = await _hover(t, target());
        _expectClear(
          t,
          part,
          target(),
          '$part hover ($mode)',
          rest,
          await _shot(t),
          at,
          ink,
          dir,
        );
        await mouse.removePointer();
        await t.pumpAndSettle();
        await _pump(t, build(), b, dir, scale: scale);
        final g = await _press(t, target());
        _expectClear(
          t,
          part,
          target(),
          '$part pressed ($mode)',
          rest,
          await _shot(t),
          at,
          ink,
          dir,
        );
        // The content keeps its place under a finger.
        final pressed = t.getRect(target().first);
        expect(
          (pressed.left - at.left).abs(),
          lessThanOrEqualTo(4),
          reason: '$part pressed: content moved',
        );
        expect(
          (pressed.right - at.right).abs(),
          lessThanOrEqualTo(4),
          reason: '$part pressed: content moved',
        );
        await g.up();
        await t.pumpAndSettle();
      });
    }
  }
}
