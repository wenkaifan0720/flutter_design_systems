// A chevron points where its part says, in both reading directions: a tree
// node's is down open and toward the reading direction closed (right in
// LTR, left in RTL); the disclosure's, the select's, the combobox's and the
// split button's point down closed and up open, alike in LTR and RTL. Read
// from the pixels, so a turn applied after a mirror shows as what it draws.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The side a chevron's glyph points to, read from the pixels: the tip is
/// the extreme edge whose ink is narrowest and most centred (an open end's
/// ink is wide, or off to one side).
Future<String> _points(WidgetTester tester, GlobalKey key, Finder glyph) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final o = tester.renderObject(glyph);
  final r = MatrixUtils.transformRect(
    o.getTransformTo(boundary),
    Offset.zero & (o as RenderBox).size,
  ).inflate(1);
  final read = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final raw = await image.toByteData();
    final size = (image.width, image.height);
    image.dispose();
    return (raw!, size);
  });
  final (ByteData raw, (int w, int h)) = read!;
  int px(int x, int y) => raw.getUint32((y * w + x) * 4);
  final l = math.max(0, r.left.floor()), t = math.max(0, r.top.floor());
  final rr = math.min(w - 1, r.right.ceil()),
      b = math.min(h - 1, r.bottom.ceil());
  final count = <int, int>{};
  for (var x = l; x <= rr; x++) {
    for (final y in [t, b]) {
      count[px(x, y)] = (count[px(x, y)] ?? 0) + 1;
    }
  }
  for (var y = t; y <= b; y++) {
    for (final x in [l, rr]) {
      count[px(x, y)] = (count[px(x, y)] ?? 0) + 1;
    }
  }
  final ground = count.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  int dist(int c) {
    var d = 0;
    for (var s = 0; s < 32; s += 8) {
      d += (((c >> s) & 0xff) - ((ground >> s) & 0xff)).abs();
    }
    return d;
  }

  var most = 0;
  for (var y = t; y <= b; y++) {
    for (var x = l; x <= rr; x++) {
      most = math.max(most, dist(px(x, y)));
    }
  }
  final ink = <(int, int)>[
    for (var y = t; y <= b; y++)
      for (var x = l; x <= rr; x++)
        if (dist(px(x, y)) > most / 2) (x, y),
  ];
  expect(ink, isNotEmpty, reason: 'no glyph drawn');
  final x0 = ink.map((p) => p.$1).reduce(math.min);
  final x1 = ink.map((p) => p.$1).reduce(math.max);
  final y0 = ink.map((p) => p.$2).reduce(math.min);
  final y1 = ink.map((p) => p.$2).reduce(math.max);
  double score(Iterable<int> along, double mid) {
    final a = along.toList();
    if (a.isEmpty) return double.infinity;
    final lo = a.reduce(math.min), hi = a.reduce(math.max);
    final mean = a.reduce((p, q) => p + q) / a.length;
    return (hi - lo + 1) + 2 * (mean - mid).abs();
  }

  final bx = math.max(1, ((x1 - x0 + 1) * 0.15).round());
  final by = math.max(1, ((y1 - y0 + 1) * 0.15).round());
  final midX = (x0 + x1) / 2, midY = (y0 + y1) / 2;
  final sides = {
    'left': score(ink.where((p) => p.$1 < x0 + bx).map((p) => p.$2), midY),
    'right': score(ink.where((p) => p.$1 > x1 - bx).map((p) => p.$2), midY),
    'up': score(ink.where((p) => p.$2 < y0 + by).map((p) => p.$1), midX),
    'down': score(ink.where((p) => p.$2 > y1 - by).map((p) => p.$1), midX),
  };
  return sides.entries.reduce((a, b) => a.value <= b.value ? a : b).key;
}

Future<void> _shot(WidgetTester tester, GlobalKey key, String name) async {
  if (_out.isEmpty) return;
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

const _out = String.fromEnvironment('CHEVRON_OUT');

Future<void> _fonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    for (final name in {
      family,
      if (!family.startsWith('packages/')) 'packages/lacquer_ui/$family',
    }) {
      final loader = FontLoader(name);
      for (final font
          in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }
}

final _chevronIcons = {
  LucideIcons.chevronDown,
  LucideIcons.chevronUp,
  LucideIcons.chevronLeft,
  LucideIcons.chevronRight,
};

/// The drawn glyph of every chevron icon under [of], top to bottom.
List<Finder> _chevrons(WidgetTester tester, Finder of) {
  final icons = find.descendant(
    of: of,
    matching: find.byWidgetPredicate(
      (w) => w is Icon && _chevronIcons.contains(w.icon),
    ),
  );
  final glyphs = [
    for (var i = 0; i < icons.evaluate().length; i++)
      find.descendant(of: icons.at(i), matching: find.byType(RichText)).first,
  ];
  glyphs.sort(
    (a, b) => tester.getCenter(a).dy.compareTo(tester.getCenter(b).dy),
  );
  return glyphs;
}

Future<GlobalKey> _pump(
  WidgetTester tester,
  TextDirection dir,
  Widget child,
) async {
  tester.view.physicalSize = const Size(480, 420);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: LacquerApp(
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: dir,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(width: 200, child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

void main() {
  setUpAll(_fonts);

  testWidgets('the reader reads: four chevrons, and a turn after a mirror', (
    tester,
  ) async {
    final key = await _pump(
      tester,
      TextDirection.ltr,
      Wrap(
        spacing: 16,
        children: [
          for (final i in [
            LucideIcons.chevronLeft,
            LucideIcons.chevronRight,
            LucideIcons.chevronUp,
            LucideIcons.chevronDown,
          ])
            Icon(i, size: 18),
          // Studio's fault: a > mirrored for RTL, then turned a quarter for
          // open, draws ^.
          Transform.rotate(
            angle: math.pi / 2,
            child: Transform.flip(
              flipX: true,
              child: const Icon(LucideIcons.chevronRight, size: 18),
            ),
          ),
        ],
      ),
    );
    final glyphs = find.descendant(
      of: find.byType(Icon),
      matching: find.byType(RichText),
    );
    final read = [
      for (var i = 0; i < 5; i++) await _points(tester, key, glyphs.at(i)),
    ];
    expect(read, ['left', 'right', 'up', 'down', 'up']);
  });

  for (final dir in TextDirection.values) {
    final rtl = dir == TextDirection.rtl;
    final along = rtl ? 'left' : 'right';

    testWidgets('a tree node points down open and $along closed, ${dir.name}', (
      tester,
    ) async {
      final controller = LacquerTreeController<String>(
        roots: const ['src', 'docs'],
        childrenOf: (x) => switch (x) {
          'src' => const ['lib'],
          'docs' => const ['guide'],
          _ => const <String>[],
        },
        expanded: const ['src'],
      );
      addTearDown(controller.dispose);
      final key = await _pump(
        tester,
        dir,
        LacquerTree<String>(
          controller: controller,
          labelOf: (x) => x,
          semanticLabel: 'files',
        ),
      );
      await _shot(tester, key, 'tree-${dir.name}');
      final glyphs = _chevrons(tester, find.byType(LacquerTree<String>));
      expect(glyphs, hasLength(2), reason: 'src (open) and docs (closed)');
      expect(
        await _points(tester, key, glyphs[0]),
        'down',
        reason: 'src, open',
      );
      expect(
        await _points(tester, key, glyphs[1]),
        along,
        reason: 'docs, closed',
      );
    });

    testWidgets('a disclosure points down closed and up open, ${dir.name}', (
      tester,
    ) async {
      final key = await _pump(
        tester,
        dir,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LacquerDisclosure(
              title: Text('Open'),
              initiallyExpanded: true,
              child: Text('inside'),
            ),
            LacquerDisclosure(title: Text('Closed'), child: Text('inside')),
          ],
        ),
      );
      await _shot(tester, key, 'disclosure-${dir.name}');
      final glyphs = _chevrons(tester, find.byType(Column).first);
      expect(glyphs, hasLength(2));
      expect(await _points(tester, key, glyphs[0]), 'up', reason: 'open');
      expect(await _points(tester, key, glyphs[1]), 'down', reason: 'closed');
    });

    testWidgets('a select points down, ${dir.name}', (tester) async {
      final key = await _pump(
        tester,
        dir,
        LacquerSelect<int>(
          labelText: 'shelf',
          value: 1,
          items: [
            for (var i = 0; i < 3; i++)
              LacquerSelectItem(value: i, label: Text('shelf $i')),
          ],
          onChanged: (_) {},
        ),
      );
      final glyphs = _chevrons(tester, find.byType(LacquerSelect<int>));
      expect(glyphs, hasLength(1));
      expect(await _points(tester, key, glyphs.single), 'down');
    });

    for (final (name, part, option) in [
      (
        'combobox',
        const LacquerCombobox<String>(
          labelText: 'Author',
          options: ['Austen', 'Baldwin', 'Woolf'],
        ),
        'Baldwin',
      ),
      (
        'split button',
        LacquerSplitButton(
          label: const Text('Export'),
          onPressed: () {},
          actions: [
            LacquerSplitAction(label: 'As a PDF', onPressed: () {}),
            LacquerSplitAction(label: 'As plain text', onPressed: () {}),
          ],
        ),
        'As a PDF',
      ),
    ]) {
      testWidgets('a $name points down closed and up open, ${dir.name}', (
        tester,
      ) async {
        final key = await _pump(tester, dir, part);
        final of = find.byWidget(part);
        var glyphs = _chevrons(tester, of);
        expect(glyphs, hasLength(1));
        expect(
          await _points(tester, key, glyphs.single),
          'down',
          reason: 'closed',
        );
        await tester.tap(glyphs.single);
        await tester.pumpAndSettle();
        expect(find.text(option), findsWidgets, reason: 'open');
        await _shot(
          tester,
          key,
          '${name.replaceAll(' ', '_')}-open-${dir.name}',
        );
        glyphs = _chevrons(tester, of);
        expect(await _points(tester, key, glyphs.single), 'up', reason: 'open');
      });
    }
  }
}
