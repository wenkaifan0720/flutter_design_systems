// Words keep 4.5:1 against what is drawn under them, read as a device shows
// them (a see-through pixel shows the window's black): rows at rest,
// hovered, focused and selected in a tree, a list, a menu, a data table, a
// select's options and a segmented button, by day and by night, LTR and
// RTL; plain Text straight under LacquerApp; and the ground LacquerHost
// paints under a MaterialApp.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _out = String.fromEnvironment('CONTRAST_OUT');

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _ratio(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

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

/// Every run of words drawn under [key] under 4.5:1 against the commonest
/// colour along its line box's top and bottom edges.
Future<List<String>> _under(
  WidgetTester tester,
  GlobalKey key,
  String what, {
  String? shot,
}) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final read = await tester.runAsync(() async {
    final image = await boundary.toImage();
    // Premultiplied: a pixel's colour over black is its RGB as stored.
    final raw = await image.toByteData();
    if (_out.isNotEmpty && shot != null) {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_out/$shot.png').writeAsBytesSync(png!.buffer.asUint8List());
    }
    final size = (image.width, image.height);
    image.dispose();
    return (raw!, size);
  });
  final (ByteData raw, (int w, int h)) = read!;
  Color at(int x, int y) {
    final i = (y * w + x) * 4;
    return Color.fromARGB(
      255,
      raw.getUint8(i),
      raw.getUint8(i + 1),
      raw.getUint8(i + 2),
    );
  }

  final faults = <String>[];
  void visit(RenderObject o) {
    if (o is RenderParagraph) {
      final words = o.text.toPlainText().trim();
      final ink = o.text.style?.color;
      if (words.isNotEmpty && ink != null && ink.a > 0 && o.hasSize) {
        final r = MatrixUtils.transformRect(
          o.getTransformTo(boundary),
          Offset.zero & o.size,
        );
        final l = math.max(0, r.left.ceil() + 1);
        final rr = math.min(w - 1, r.right.floor() - 1);
        final t = math.max(0, r.top.ceil());
        final b = math.min(h - 1, r.bottom.floor() - 1);
        if (rr > l && b > t) {
          final count = <int, int>{};
          for (var x = l; x <= rr; x++) {
            for (final y in [t, b]) {
              final c = at(x, y).toARGB32();
              count[c] = (count[c] ?? 0) + 1;
            }
          }
          final ground = Color(
            count.entries.reduce((a, b) => a.value >= b.value ? a : b).key,
          );
          final seen = Color.alphaBlend(ink, ground);
          final ratio = _ratio(seen, ground);
          // An icon's glyph (a private-use code point) holds 3:1.
          final icon = words.runes.every((r) => r >= 0xE000 && r <= 0xF8FF);
          if (ratio < (icon ? 3 : 4.5)) {
            faults.add(
              '$what: "$words" ${ratio.toStringAsFixed(2)}:1 '
              '(${_hex(seen)} on ${_hex(ground)})',
            );
          }
        }
      }
    }
    o.visitChildren(visit);
  }

  visit(boundary);
  return faults;
}

typedef _Part = ({
  String name,
  Widget Function() build,
  // Opens it (a menu, a select) once pumped.
  Future<void> Function(WidgetTester tester)? open,
  // The words of rows to hover, one at a time.
  List<String> hover,
  // Keys that bring focus to a row once open.
  List<LogicalKeyboardKey> focusKeys,
});

final _disposers = <void Function()>[];

List<_Part> _parts() => [
  (
    name: 'tree',
    build: () {
      final controller = LacquerTreeController<String>(
        roots: const ['src', 'docs'],
        childrenOf: (x) => switch (x) {
          'src' => const ['lib', 'test'],
          'lib' => const ['main.dart', 'app.dart'],
          _ => const <String>[],
        },
        expanded: const ['src', 'lib'],
      )..select('main.dart');
      _disposers.add(controller.dispose);
      return LacquerTree<String>(
        controller: controller,
        labelOf: (x) => x,
        semanticLabel: 'files',
      );
    },
    open: null,
    hover: const ['lib', 'app.dart', 'docs'],
    focusKeys: const [LogicalKeyboardKey.tab, LogicalKeyboardKey.arrowDown],
  ),
  (
    name: 'list',
    build: () => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          LacquerListTile(
            title: 'row $i',
            subtitle: 'detail $i',
            selected: i == 1,
            onTap: () {},
          ),
      ],
    ),
    open: null,
    hover: const ['row 0', 'row 2'],
    focusKeys: const [LogicalKeyboardKey.tab],
  ),
  (
    name: 'menu',
    build: () => LacquerMenu(
      builder: (context, toggle, open) =>
          LacquerButton(onPressed: toggle, child: const Text('more')),
      items: [
        for (var i = 0; i < 4; i++)
          LacquerMenuItem(label: 'action $i', onPressed: () {}),
      ],
    ),
    open: (tester) async {
      await tester.tap(find.byType(LacquerButton).first);
      await tester.pumpAndSettle();
    },
    hover: const ['action 1', 'action 3'],
    focusKeys: const [LogicalKeyboardKey.arrowDown],
  ),
  (
    name: 'table',
    build: () {
      final controller = LacquerTableController<Map<String, String>>(
        rows: [
          for (var i = 0; i < 4; i++) {'id': '#$i', 'what': 'step $i'},
        ],
        columns: const [
          LacquerDataColumn(id: 'id', label: 'run'),
          LacquerDataColumn(id: 'what', label: 'what'),
        ],
      );
      controller.toggle(controller.rows[1]);
      _disposers.add(controller.dispose);
      return LacquerDataTable<Map<String, String>>(
        controller: controller,
        cell: (run, column) => run[column] ?? '',
      );
    },
    open: null,
    hover: const ['step 0', 'step 2'],
    focusKeys: const [LogicalKeyboardKey.tab, LogicalKeyboardKey.arrowDown],
  ),
  (
    name: 'select',
    build: () => LacquerSelect<int>(
      labelText: 'option',
      value: 1,
      items: [
        for (var i = 0; i < 4; i++)
          LacquerSelectItem(value: i, label: 'option $i'),
      ],
      onChanged: (_) {},
    ),
    open: (tester) async {
      await tester.tap(_words('option 1').first);
      await tester.pumpAndSettle();
    },
    hover: const ['option 0', 'option 2'],
    focusKeys: const [LogicalKeyboardKey.arrowDown],
  ),
  (
    name: 'segments',
    build: () => LacquerSegmentedButton<int>(
      segments: [
        for (var i = 0; i < 3; i++) LacquerSegment(value: i, label: 'seg $i'),
      ],
      value: 0,
      onChanged: (_) {},
    ),
    open: null,
    hover: const ['seg 1', 'seg 2'],
    focusKeys: const [LogicalKeyboardKey.tab, LogicalKeyboardKey.tab],
  ),
];

Future<GlobalKey> _pump(
  WidgetTester tester,
  Brightness b,
  TextDirection dir,
  Widget child,
) async {
  tester.view.physicalSize = const Size(520, 420);
  tester.view.devicePixelRatio = 1;
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: LacquerApp(
        brightness: b,
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: dir,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(width: 320, child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key;
}

// Lacquer sets some words in capitals: words are found by their letters.
Finder _words(String w) => find.byWidgetPredicate(
  (x) => x is RichText && x.text.toPlainText().toLowerCase() == w.toLowerCase(),
);

void main() {
  setUpAll(_fonts);
  tearDown(() {
    for (final d in _disposers) {
      d();
    }
    _disposers.clear();
  });

  for (final b in Brightness.values) {
    testWidgets('plain Text under LacquerApp reads 4.5:1 by ${b.name}', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      final key = await _pump(
        tester,
        b,
        TextDirection.ltr,
        const Text('plain words'),
      );
      expect(
        await _under(
          tester,
          key,
          'bare text ${b.name}',
          shot: '${b.name}-bare',
        ),
        isEmpty,
      );
    });

    testWidgets('LacquerHost paints its ground under a MaterialApp by '
        '${b.name}', (tester) async {
      tester.view.physicalSize = const Size(200, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) =>
                LacquerHost(brightness: b, child: child!),
            home: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final alpha = await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final raw = await image.toByteData();
        image.dispose();
        return raw!.getUint8(100 * 200 * 4 + 100 * 4 + 3);
      });
      expect(alpha, 255);
    });

    for (final dir in TextDirection.values) {
      for (final part in _parts()) {
        testWidgets('${part.name} rows read 4.5:1 at rest, hovered, focused '
            'and selected, by ${b.name}, ${dir.name}', (tester) async {
          addTearDown(tester.view.reset);
          final faults = <String>[];
          final tag = '${b.name}-${dir.name}-${part.name}';
          final key = await _pump(tester, b, dir, part.build());
          await part.open?.call(tester);
          faults.addAll(
            await _under(tester, key, '$tag rest', shot: '$tag-rest'),
          );
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: const Offset(510, 410));
          for (final (i, w) in part.hover.indexed) {
            final f = _words(w);
            if (f.evaluate().isEmpty) {
              faults.add('$tag: no "$w" to hover');
              continue;
            }
            await mouse.moveTo(tester.getCenter(f.first));
            await tester.pumpAndSettle();
            faults.addAll(
              await _under(
                tester,
                key,
                '$tag hover "$w"',
                shot: i == 0 ? '$tag-hover' : null,
              ),
            );
          }
          await mouse.moveTo(const Offset(510, 410));
          await tester.pumpAndSettle();
          await mouse.removePointer();
          for (final k in part.focusKeys) {
            await tester.sendKeyEvent(k);
            await tester.pumpAndSettle();
          }
          faults.addAll(
            await _under(tester, key, '$tag focus', shot: '$tag-focus'),
          );
          expect(faults, isEmpty, reason: faults.join('\n'));
        });
      }
    }
  }
}
