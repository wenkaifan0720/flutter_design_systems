// Words on a filled part keep their contrast over its fringes. The parts sheet
// is drawn twice by night and by day: once at zero orders, where every printed
// face is flat ink and its words stand out from it, and once as it is, at rest
// and with each part held down. Each word's colour (its core) is measured
// against the face round it, from its anti-aliased edge out to 3 px and from
// 3 to 8 px, past its halo. WCAG 2 relative luminance.
import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui_example/sheets/forms.dart';
import 'package:polariscope_ui_example/sheets/lists.dart';
import 'package:polariscope_ui_example/sheets/parts.dart';
import 'package:polariscope_ui_example/sheets/pickers.dart';

/// Words keep 4.5:1 (WCAG AA); icons 3:1.
const double _words = 4.5;
const double _icons = 3;

/// Device pixels per logical pixel in the captures.
const double _dpr = 2;

class _Target {
  const _Target(
    this.name,
    this.part,
    this.words, {
    this.icons = const [],
    this.sheet = const PartsSheet(),
  });

  final String name;

  /// The sheet it is on.
  final Widget sheet;

  /// The part pressed for the held state.
  final Finder Function() part;

  /// Its words, and the icons on it.
  final List<Finder Function()> words;
  final List<Finder Function()> icons;
}

final _targets = <_Target>[
  _Target(
    'primary button',
    () => find.widgetWithText(PolariscopeButton, 'Start'),
    [() => find.text('Start')],
  ),
  _Target(
    'danger button',
    () => find.widgetWithText(PolariscopeButton, 'Delete'),
    [
      () => find.descendant(
        of: find.widgetWithText(PolariscopeButton, 'Delete'),
        matching: find.text('Delete'),
      ),
    ],
  ),
  _Target(
    'dialog action',
    () => find.widgetWithText(PolariscopeButton, 'Discard'),
    [() => find.text('Discard')],
  ),
  _Target('chosen segment', () => find.text('Weekdays'), [
    () => find.text('Weekdays'),
  ]),
  _Target(
    'chosen tab',
    () => find.descendant(
      of: find.byType(PolariscopeTabBar),
      matching: find.text('Today'),
    ),
    [
      () => find.descendant(
        of: find.byType(PolariscopeTabBar),
        matching: find.text('Today'),
      ),
    ],
  ),
  _Target(
    'chosen chip',
    () => find.widgetWithText(PolariscopeChip, 'Billable'),
    [
      () => find.descendant(
        of: find.widgetWithText(PolariscopeChip, 'Billable'),
        matching: find.text('Billable'),
      ),
    ],
  ),
  _Target(
    'selected row',
    () => find.widgetWithText(PolariscopeListTile, 'Field guide'),
    [() => find.text('Field guide'), () => find.text('8 tasks · 3h 05m')],
    icons: [
      () => find.descendant(
        of: find.widgetWithText(PolariscopeListTile, 'Field guide'),
        matching: find.byType(PolariscopeIcon),
      ),
    ],
  ),
  _Target(
    'chosen destination',
    () => find.descendant(
      of: find.byType(PolariscopeNavigationBar),
      matching: find.text('Today'),
    ),
    [
      () => find.descendant(
        of: find.byType(PolariscopeNavigationBar),
        matching: find.text('Today'),
      ),
    ],
  ),
  // The forms, lists and pickers sheets' filled parts.
  _Target('chosen toggle', () => find.text('Bold'), [
    () => find.text('Bold'),
  ], sheet: const FormsSheet()),
  _Target('primary split button', () => find.text('Save'), [
    () => find.text('Save'),
  ], sheet: const FormsSheet()),
  _Target('selected table row', () => _inTable(find.text('Contoso')), [
    () => _inTable(find.text('Contoso')),
    () => _inTable(find.text('£760')),
    () => _inTable(find.text('Due')),
  ], sheet: const ListsSheet()),
  _Target(
    'current page',
    () => find.descendant(
      of: find.byType(PolariscopePagination),
      matching: find.text('1'),
    ),
    [
      () => find.descendant(
        of: find.byType(PolariscopePagination),
        matching: find.text('1'),
      ),
    ],
    sheet: const ListsSheet(),
  ),
  _Target('sent bubble', () => find.text('Sending them now.'), [
    () => find.text('Sending them now.'),
  ], sheet: const ListsSheet()),
  _Target('chosen day', () => _inCalendar(0, '18'), [
    () => _inCalendar(0, '18'),
  ], sheet: const PickersSheet()),
  _Target('range ends', () => _inCalendar(1, '8'), [
    () => _inCalendar(1, '8'),
    () => _inCalendar(1, '12'),
  ], sheet: const PickersSheet()),
];

Finder _inTable(Finder f) => find.descendant(
  of: find.byWidgetPredicate((w) => w is PolariscopeDataTable),
  matching: f,
);

Finder _inCalendar(int i, String day) => find.descendant(
  of: find.byType(PolariscopeCalendar).at(i),
  matching: find.text(day),
);

/// A capture's relative luminance, row by row.
class _Shot {
  _Shot(this.w, this.h, this.l);

  final int w;
  final int h;
  final Float64List l;

  double at(int x, int y) => l[y * w + x];
}

double _lin(int c) {
  final s = c / 255;
  return s <= 0.04045
      ? s / 12.92
      : math.pow((s + 0.055) / 1.055, 2.4) as double;
}

double _ratio(double a, double b) =>
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

final _root = GlobalKey();

Future<_Shot> _grab(WidgetTester tester, Rect r) async {
  final ro = tester.renderObject<RenderRepaintBoundary>(find.byKey(_root));
  final layer = ro.debugLayer! as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final px = data.buffer.asUint8List();
  final l = Float64List(image.width * image.height);
  for (var i = 0; i < l.length; i++) {
    l[i] =
        0.2126 * _lin(px[i * 4]) +
        0.7152 * _lin(px[i * 4 + 1]) +
        0.0722 * _lin(px[i * 4 + 2]);
  }
  final shot = _Shot(image.width, image.height, l);
  image.dispose();
  return shot;
}

/// Chebyshev distance (device px) from [mask], up to [limit].
Int32List _distance(int w, int h, List<bool> mask, int limit) {
  final d = Int32List(w * h)..fillRange(0, w * h, limit + 1);
  final q = Queue<int>();
  for (var i = 0; i < w * h; i++) {
    if (mask[i]) {
      d[i] = 0;
      q.add(i);
    }
  }
  while (q.isNotEmpty) {
    final i = q.removeFirst();
    if (d[i] >= limit) continue;
    final x = i % w;
    final y = i ~/ w;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final nx = x + dx;
        final ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        final j = ny * w + nx;
        if (d[j] > d[i] + 1) {
          d[j] = d[i] + 1;
          q.add(j);
        }
      }
    }
  }
  return d;
}

/// The pixels of [grow] reached from [seeds] through 4-neighbours.
List<bool> _flood(int w, int h, List<bool> grow, Iterable<int> seeds) {
  final out = List<bool>.filled(w * h, false);
  final q = Queue<int>();
  for (final s in seeds) {
    if (grow[s] && !out[s]) {
      out[s] = true;
      q.add(s);
    }
  }
  while (q.isNotEmpty) {
    final i = q.removeFirst();
    final x = i % w;
    final y = i ~/ w;
    for (final (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      final j = ny * w + nx;
      if (grow[j] && !out[j]) {
        out[j] = true;
        q.add(j);
      }
    }
  }
  return out;
}

class _Reading {
  _Reading(this.word, this.near, this.wide, this.bar);

  final String word;
  final double near;
  final double wide;
  final double bar;

  bool get ok => near >= bar && wide >= bar;

  @override
  String toString() =>
      '${near.toStringAsFixed(2)} near, ${wide.toStringAsFixed(2)} '
      'past the halo (needs $bar)';
}

/// Every word and icon of [t]: in [window] (logical, in the view), [ref] the
/// flat-ink capture, [shot] the one measured.
List<_Reading> _measure(
  WidgetTester tester,
  _Target t,
  Rect window,
  _Shot ref,
  _Shot shot,
) {
  final w = ref.w;
  final h = ref.h;
  Rect dev(Rect r) => Rect.fromLTRB(
    (r.left - window.left) * _dpr,
    (r.top - window.top) * _dpr,
    (r.right - window.left) * _dpr,
    (r.bottom - window.top) * _dpr,
  );
  final items = [
    for (final f in t.words) (f(), _words),
    for (final f in t.icons) (f(), _icons),
  ];
  // The face: the ink beside the first word, flooded, its holes (the words)
  // filled, then kept 2 px clear of its edge.
  final first = dev(tester.getRect(items.first.$1.first));
  final sx = (first.left - 2 * _dpr).round().clamp(0, w - 1);
  final sy = first.center.dy.round().clamp(0, h - 1);
  final ink = ref.at(sx, sy);
  final inkLike = [for (var i = 0; i < w * h; i++) _ratio(ref.l[i], ink) < 1.1];
  final face0 = _flood(w, h, inkLike, [sy * w + sx]);
  final border = [
    for (var x = 0; x < w; x++) ...[x, (h - 1) * w + x],
    for (var y = 0; y < h; y++) ...[y * w, y * w + w - 1],
  ];
  final outside = _flood(w, h, [for (final f in face0) !f], border);
  final area = [for (final o in outside) !o];
  final edge = _distance(w, h, outside, 2);
  final marks = [
    for (var i = 0; i < w * h; i++) area[i] && _ratio(ref.l[i], ink) >= 2,
  ];
  final anyWord = _distance(w, h, marks, 2);
  final out = <_Reading>[];
  var icon = 0;
  for (final (finder, bar) in items) {
    for (final e in finder.evaluate()) {
      final box = e.renderObject! as RenderBox;
      final r = dev(box.localToGlobal(Offset.zero) & box.size).inflate(2);
      final mine = List<bool>.filled(w * h, false);
      final values = <double>[];
      for (
        var y = math.max(0, r.top.floor());
        y < math.min(h, r.bottom.ceil());
        y++
      ) {
        for (
          var x = math.max(0, r.left.floor());
          x < math.min(w, r.right.ceil());
          x++
        ) {
          final i = y * w + x;
          if (marks[i]) {
            mine[i] = true;
            values.add(shot.l[i]);
          }
        }
      }
      if (values.length < 8) continue;
      values.sort();
      final dark = values[values.length ~/ 2] < ink;
      final n = math.max(1, values.length * 15 ~/ 100);
      final core = dark
          ? values.take(n).toList()
          : values.skip(values.length - n).toList();
      final colour = core.reduce((a, b) => a + b) / core.length;
      final d = _distance(w, h, mine, 16);
      var near = double.infinity;
      var wide = double.infinity;
      for (var i = 0; i < w * h; i++) {
        if (d[i] <= 2 || d[i] > 16 || edge[i] <= 2 || anyWord[i] <= 2) continue;
        final c = _ratio(shot.l[i], colour);
        if (d[i] <= 6) {
          near = math.min(near, c);
        } else {
          wide = math.min(wide, c);
        }
      }
      final label = e.widget is Text
          ? "'${(e.widget as Text).data}'"
          : 'icon ${++icon}';
      out.add(_Reading('${t.name} $label', near, wide, bar));
    }
  }
  return out;
}

Future<void> _pumpSheet(
  WidgetTester tester,
  Widget sheet,
  Brightness brightness,
  PolariscopeEffects effects,
) async {
  tester.view
    ..physicalSize = const Size(1440, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: PolariscopeApp(
        brightness: brightness,
        effects: effects,
        home: sheet,
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    testWidgets('filled parts keep their words readable by $field', (
      tester,
    ) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      final readings = <String, _Reading>{};
      // Each sheet's targets, measured on that sheet.
      final sheets = <Type, List<_Target>>{};
      for (final t in _targets) {
        (sheets[t.sheet.runtimeType] ??= []).add(t);
      }
      for (final targets in sheets.values) {
        final sheet = targets.first.sheet;
        final windows = <_Target, Rect>{};
        final refs = <_Target, _Shot>{};
        await _pumpSheet(
          tester,
          sheet,
          brightness,
          const PolariscopeEffects(orders: 0, residual: 0, press: 0),
        );
        final view = Offset.zero & tester.view.physicalSize;
        for (final t in targets) {
          expect(t.part(), findsWidgets, reason: t.name);
          for (final w in [...t.words, ...t.icons]) {
            expect(w(), findsWidgets, reason: t.name);
          }
          final part = tester.getRect(t.part().first);
          windows[t] = part.inflate(16).intersect(view);
          refs[t] = await _grab(tester, windows[t]!);
        }
        await _pumpSheet(
          tester,
          sheet,
          brightness,
          PolariscopeEffects.standard,
        );
        for (final t in targets) {
          for (final r in _measure(
            tester,
            t,
            windows[t]!,
            refs[t]!,
            await _grab(tester, windows[t]!),
          )) {
            readings['${r.word} at rest'] = r;
          }
          final press = await tester.startGesture(
            tester.getCenter(t.part().first),
          );
          for (var i = 0; i < 8; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          for (final r in _measure(
            tester,
            t,
            windows[t]!,
            refs[t]!,
            await _grab(tester, windows[t]!),
          )) {
            readings['${r.word} held'] = r;
          }
          await press.cancel();
          await tester.pump(const Duration(seconds: 1));
        }
      }
      expect(readings.length, greaterThanOrEqualTo(_targets.length * 2));
      final low = [
        for (final e in readings.entries)
          if (!e.value.ok) '${e.key}: ${e.value}',
      ];
      expect(
        low,
        isEmpty,
        reason: [for (final e in readings.entries) '${e.key}: ${e.value}']
            .join('\n'),
      );
      // A selected row's second line, the softest words on a print, keeps
      // 5.5:1 under a press.
      final soft = readings["selected row '8 tasks · 3h 05m' held"]!;
      expect(
        math.min(soft.near, soft.wide),
        greaterThanOrEqualTo(5.5),
        reason: '$soft',
      );
    });
  }
}
