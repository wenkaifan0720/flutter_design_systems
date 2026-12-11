// The state surfaces of the Round A parts in Minimal: hover, focus and press
// on an accordion header, a checkbox group's lines and a toolbar control.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'support/plain_page.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  double width = 440,
}) => MinimalApp(
  light: MinimalThemeData.standard(Brightness.light),
  dark: MinimalThemeData.standard(Brightness.dark),
  brightness: brightness,
  home: Builder(
    builder: (context) => ColoredBox(
      color: context.minimalTheme.background,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(width: width, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

Widget _accordion({
  bool multiple = false,
  Set<String> initial = const {'Delivery times'},
  ValueChanged<Set<String>>? onChanged,
  int? headingLevel,
}) => MinimalAccordion<String>(
  multiple: multiple,
  initiallyExpanded: initial,
  onExpansionChanged: onChanged,
  headingLevel: headingLevel,
  children: [
    for (final (q, a) in _questions)
      MinimalDisclosure(
        value: q,
        title: Text(q),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a),
            MinimalButton(
              onPressed: () {},
              variant: MinimalButtonVariant.ghost,
              child: Text('Track $q'),
            ),
          ],
        ),
      ),
  ],
);

const _alerts = ['Orders', 'Messages', 'Offers'];

Widget _group({
  Set<String>? value,
  ValueChanged<Set<String>>? onChanged,
  String? errorText,
  String? selectAll = 'All alerts',
  Axis direction = Axis.vertical,
}) => MinimalCheckboxGroup<String>(
  options: _alerts,
  labelOf: (o) => o,
  value: value,
  onChanged: onChanged,
  labelText: 'Send me alerts about',
  helperText: 'Choose at least one.',
  errorText: errorText,
  selectAllLabel: selectAll,
  direction: direction,
);

Widget _toolbar({
  Set<String> on = const {},
  ValueChanged<String>? press,
  Widget? field,
}) => MinimalToolbar(
  semanticLabel: 'Text formatting',
  children: [
    for (final style in const ['Bold', 'Italic', 'Underline'])
      MinimalIconButton(
        Icon(switch (style) {
          'Bold' => LucideIcons.bold,
          'Italic' => LucideIcons.italic,
          _ => LucideIcons.underline,
        }),
        semanticLabel: style,
        selected: on.contains(style),
        variant: MinimalIconButtonVariant.ghost,
        onPressed: () => press?.call(style),
      ),
    const MinimalButton(
      onPressed: null,
      variant: MinimalButtonVariant.ghost,
      child: Text('Archive'),
    ),
    ?field,
    MinimalButton(
      onPressed: () {},
      variant: MinimalButtonVariant.ghost,
      child: const Text('Clear formatting'),
    ),
  ],
);

// State-surface padding: each hover, focus and press surface on an
// accordion header and a checkbox-group row stands round its content with
// equal room on every side (the surface reaching past the column's keyline
// by the row's padding), and the content stays put while it shows. Measured
// on the drawn pixels at native size: the surface is what a state changes,
// the content the ink inside it at rest; each side is pinned within 2 px.
const _shot = ValueKey<String>('state-padding');

typedef _Box = ({int l, int t, int r, int b});

Future<(Uint8List, int, int)> _raw(WidgetTester tester, double ratio) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: ratio);
    final data = await image.toByteData();
    final out = (data!.buffer.asUint8List(), image.width, image.height);
    image.dispose();
    return out;
  }))!;
}

int _at(Uint8List px, int w, int x, int y) => (y * w + x) * 4;

bool _differs(Uint8List a, int i, Uint8List b, int j, [int over = 60]) =>
    (a[i] - b[j]).abs() +
        (a[i + 1] - b[j + 1]).abs() +
        (a[i + 2] - b[j + 2]).abs() >
    over;

/// Where [state] differs from [rest] between rows [top] and [bottom].
_Box? _diff(Uint8List rest, Uint8List state, int w, int top, int bottom) {
  int? l, t, r, b;
  for (var y = top; y < bottom; y++) {
    for (var x = 0; x < w; x++) {
      final i = _at(rest, w, x, y);
      if (!_differs(rest, i, state, i, 24)) continue;
      l = l == null ? x : math.min(l, x);
      r = r == null ? x : math.max(r, x);
      t ??= y;
      b = y;
    }
  }
  return l == null ? null : (l: l, t: t!, r: r! + 1, b: b! + 1);
}

/// The ink at rest inside [box]: what differs from the box's commonest
/// colour, rules that cross most of it left out.
_Box? _ink(Uint8List px, int w, _Box box) {
  final counts = <int, int>{};
  for (var y = box.t; y < box.b; y++) {
    for (var x = box.l; x < box.r; x++) {
      final i = _at(px, w, x, y);
      final key = (px[i] << 16) | (px[i + 1] << 8) | px[i + 2];
      counts[key] = (counts[key] ?? 0) + 1;
    }
  }
  final common = counts.entries
      .reduce((a, b) => a.value >= b.value ? a : b)
      .key;
  final ground = Uint8List.fromList([
    common >> 16,
    (common >> 8) & 255,
    common & 255,
    255,
  ]);
  bool inked(int x, int y) => _differs(px, _at(px, w, x, y), ground, 0);
  final rows = <int>{}, columns = <int>{};
  for (var y = box.t; y < box.b; y++) {
    var n = 0;
    for (var x = box.l; x < box.r; x++) {
      if (inked(x, y)) n++;
    }
    if (n > (box.r - box.l) * .7) rows.add(y);
  }
  for (var x = box.l; x < box.r; x++) {
    var n = 0;
    for (var y = box.t; y < box.b; y++) {
      if (inked(x, y)) n++;
    }
    if (n > (box.b - box.t) * .7) columns.add(x);
  }
  int? l, t, r, b;
  for (var y = box.t; y < box.b; y++) {
    if (rows.contains(y)) continue;
    for (var x = box.l; x < box.r; x++) {
      if (columns.contains(x) || !inked(x, y)) continue;
      l = l == null ? x : math.min(l, x);
      r = r == null ? x : math.max(r, x);
      t ??= y;
      b = y;
    }
  }
  return l == null ? null : (l: l, t: t!, r: r! + 1, b: b! + 1);
}

Widget _framed(
  Widget part,
  Brightness brightness,
  TextDirection direction,
  double scale,
) => host(
  RepaintBoundary(
    key: _shot,
    child: plainPage(Padding(padding: const EdgeInsets.all(24), child: part)),
  ),
  brightness: brightness,
  direction: direction,
  scale: scale,
);

Future<void> _measure(
  WidgetTester tester, {
  required String part,
  required Widget child,
  required String target,
  required String variant,
  required Brightness brightness,
  required TextDirection direction,
  required double scale,
}) async {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(_framed(child, brightness, direction, scale));
  await tester.pumpAndSettle();
  bool same(String s) => s.toLowerCase() == target.toLowerCase();
  final byText = find.byWidgetPredicate(
    (w) => switch (w) {
      Text(:final data?) => same(data),
      RichText(:final text) => same(text.toPlainText()),
      _ => false,
    },
  );
  final title =
      (byText.evaluate().isNotEmpty
              ? byText
              : find.byWidgetPredicate(
                  (w) => w is Semantics && same(w.properties.label ?? ''),
                ))
          .first;
  final origin = tester.getTopLeft(find.byKey(_shot));
  Rect local(Rect r) => r.shift(-origin);
  final at = local(tester.getRect(title));
  final reach = (24 * scale + 12).round();
  final top = math.max(0, at.top.floor() - reach);
  final (rest, w, h) = await _raw(tester, 1);
  final bottom = math.min(h, at.bottom.ceil() + reach);
  final restRect = tester.getRect(title);
  Future<void> state(
    String name,
    Future<void> Function() on,
    Future<void> Function() off,
  ) async {
    await on();
    final (px, _, _) = await _raw(tester, 1);
    final moved = tester.getRect(title).topLeft - restRect.topLeft;
    final surface = _diff(rest, px, w, top, bottom);
    final ink = surface == null ? null : _ink(rest, w, surface);
    // The content stays where it was.
    expect(
      moved,
      Offset.zero,
      reason: '$part $name $variant moved its content',
    );
    final pin = _pins['$part $name $variant'];
    if (pin != null) {
      expect(surface, isNotNull, reason: '$part $name $variant has no surface');
      expect(ink, isNotNull);
      final start = direction == TextDirection.ltr
          ? ink!.l - surface!.l
          : surface!.r - ink!.r;
      final end = direction == TextDirection.ltr
          ? surface.r - ink.r
          : ink.l - surface.l;
      final sides = (
        start: start,
        end: end,
        top: ink.t - surface.t,
        bottom: surface.b - ink.b,
      );
      for (final (side, got, want) in [
        ('start', sides.start, pin.start),
        ('end', sides.end, pin.end),
        ('top', sides.top, pin.top),
        ('bottom', sides.bottom, pin.bottom),
      ]) {
        expect(
          (got - want).abs(),
          lessThanOrEqualTo(2),
          reason: '$part $name $variant: $side is $got, pinned at $want',
        );
      }
    }
    await off();
    await tester.pumpAndSettle();
  }

  final mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await state('hover', () async {
    await mouse.moveTo(tester.getCenter(title));
    await tester.pumpAndSettle();
  }, () async => mouse.moveTo(Offset.zero));
  await state('focus', () async {
    // Tab until the focus is on the target's line.
    // The focus is on the target's line: the row itself, or the box beside
    // its words.
    bool holds() {
      final node = FocusManager.instance.primaryFocus;
      if (node == null || node is FocusScopeNode || node.context == null) {
        return false;
      }
      final line = tester.getRect(title);
      final rect = node.rect;
      return rect.top <= line.center.dy &&
          rect.bottom >= line.center.dy &&
          rect.height < line.height * 3 + 48;
    }

    for (var i = 0; i < 20 && !holds(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(holds(), isTrue, reason: 'Tab never reached $target');
  }, () async => FocusManager.instance.primaryFocus?.unfocus());
  await state(
    'press',
    () async {
      await mouse.moveTo(tester.getCenter(title));
      await tester.pumpAndSettle();
      await mouse.down(tester.getCenter(title));
      await tester.pump(const Duration(milliseconds: 400));
    },
    () async {
      await mouse.cancel();
      await mouse.moveTo(Offset.zero);
    },
  );
}

Future<void> _fonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final bare = family.startsWith('packages/')
        ? family.split('/').skip(2).join('/')
        : family;
    for (final name in {family, bare, 'packages/minimal_ui/$bare'}) {
      final loader = FontLoader(name);
      for (final font
          in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }
}

typedef _Sides = ({int start, int end, int top, int bottom});

/// Each surface's room round its content, as drawn (LTR start is left).
const _pins = <String, _Sides>{
  'accordion hover day': (start: 13, end: 15, top: 16, bottom: 17),
  'accordion focus day': (start: 13, end: 15, top: 16, bottom: 17),
  'accordion press day': (start: 13, end: 15, top: 16, bottom: 17),
  'accordion hover night': (start: 13, end: 15, top: 16, bottom: 16),
  'accordion focus night': (start: 13, end: 15, top: 16, bottom: 16),
  'accordion press night': (start: 13, end: 15, top: 16, bottom: 16),
  'accordion hover rtl': (start: 12, end: 15, top: 16, bottom: 16),
  'accordion focus rtl': (start: 12, end: 15, top: 16, bottom: 16),
  'accordion press rtl': (start: 12, end: 15, top: 16, bottom: 16),
  'accordion hover text200': (start: 14, end: 15, top: 17, bottom: 17),
  'accordion focus text200': (start: 14, end: 15, top: 17, bottom: 17),
  'accordion press text200': (start: 14, end: 15, top: 17, bottom: 17),
};

void main() {
  setUpAll(_fonts);
  for (final (variant, brightness, direction, scale) in [
    ('day', Brightness.light, TextDirection.ltr, 1.0),
    ('night', Brightness.dark, TextDirection.ltr, 1.0),
    ('rtl', Brightness.light, TextDirection.rtl, 1.0),
    ('text200', Brightness.light, TextDirection.ltr, 2.0),
  ]) {
    testWidgets('accordion header: $variant', (tester) async {
      await _measure(
        tester,
        part: 'accordion',
        child: _accordion(),
        target: 'Returns',
        variant: variant,
        brightness: brightness,
        direction: direction,
        scale: scale,
      );
    });
    testWidgets('checkbox row: $variant', (tester) async {
      await _measure(
        tester,
        part: 'checkbox',
        child: _group(value: const {'Orders'}, onChanged: (_) {}),
        target: 'Messages',
        variant: variant,
        brightness: brightness,
        direction: direction,
        scale: scale,
      );
    });
    testWidgets('select-all row: $variant', (tester) async {
      await _measure(
        tester,
        part: 'selectall',
        child: _group(value: const {'Orders'}, onChanged: (_) {}),
        target: 'All alerts',
        variant: variant,
        brightness: brightness,
        direction: direction,
        scale: scale,
      );
    });
    testWidgets('toolbar item: $variant', (tester) async {
      await _measure(
        tester,
        part: 'toolbar',
        child: _toolbar(),
        target: 'Bold',
        variant: variant,
        brightness: brightness,
        direction: direction,
        scale: scale,
      );
    });
  }
}
