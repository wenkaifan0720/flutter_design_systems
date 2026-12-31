// A piece that turns dark, or white in the dark, as it is chosen: its words can be read in every frame of the turn.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

final _picture = GlobalKey();

double _against(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// How the words at [box] stand against what is right round them.
Future<double> _read(WidgetTester tester, Rect box) async {
  const ratio = 3.0;
  return (await tester.runAsync(() async {
    final image =
        await (_picture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage(pixelRatio: ratio);
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    final wide = image.width;
    image.dispose();
    final seen = <int, int>{};
    for (var y = (box.top * ratio).ceil(); y < box.bottom * ratio - 1; y++) {
      for (var x = (box.left * ratio).ceil(); x < box.right * ratio - 1; x++) {
        final p = bytes.getUint32((y * wide + x) * 4);
        seen[p] = (seen[p] ?? 0) + 1;
      }
    }
    Color of(int p) => Color((p & 0xff) << 24 | p >> 8);
    final ground = of(
      seen.entries.reduce((a, b) => a.value >= b.value ? a : b).key,
    );
    return seen.keys.map((p) => _against(of(p), ground)).reduce(math.max);
  }))!;
}

final _folders = NothingTreeController<String>(
  roots: ['Studio', 'Harbour'],
  childrenOf: (_) => const [],
);

/// Each piece, chosen or not, and the words looked at.
final Map<String, (Widget Function(bool on), Finder)> _pieces = {
  'a list row': (
    (on) => NothingListTile(
      title: const Text('Harbour'),
      selected: on,
      onTap: () {},
    ),
    find.text('Harbour'),
  ),
  'a chip': (
    (on) => NothingChip(
      label: const Text('Harbour'),
      selected: on,
      onSelected: (_) {},
    ),
    find.text('Harbour'),
  ),
  'a page number': (
    (on) =>
        NothingPagination(page: on ? 2 : 0, pageCount: 5, onChanged: (_) {}),
    find.text('3'),
  ),
  'a day': (
    (on) => NothingCalendar(
      firstDate: DateTime(2026, 6),
      lastDate: DateTime(2026, 6, 30),
      selectedDate: DateTime(2026, 6, on ? 18 : 3),
      currentDate: DateTime(2026, 6, 10),
      onDateChanged: (_) {},
    ),
    find.text('18'),
  ),
  'a step': (
    (on) => NothingStepProgress(
      steps: const ['Route', 'Pay'],
      currentStep: on ? 1 : 0,
    ),
    find.text('2'),
  ),
  'a tree row': (
    (on) {
      _folders.select(on ? 'Harbour' : 'Studio');
      return NothingTree<String>(controller: _folders, labelOf: (f) => f);
    },
    find.text('Harbour'),
  ),
  'a round button': (
    (on) => NothingIconButton(
      icon: const NothingIcon(NothingIcons.check, key: ValueKey('sign')),
      semanticLabel: 'Done',
      isSelected: on,
      onPressed: () {},
    ),
    find.byKey(const ValueKey('sign')),
  ),
  'a tag': (
    (on) => NothingTag(label: const Text('Harbour'), active: on),
    find.text('Harbour'),
  ),
  'a place in a side bar': (
    (on) => SizedBox(
      height: 200,
      child: NothingNavigationRail(
        extended: true,
        selectedIndex: on ? 1 : 0,
        onDestinationSelected: (_) {},
        destinations: const [
          NothingDestination(
            icon: NothingIcon(NothingIcons.home),
            label: 'Studio',
          ),
          NothingDestination(
            icon: NothingIcon(NothingIcons.settings),
            label: 'Harbour',
          ),
        ],
      ),
    ),
    find.text('Harbour'),
  ),
  'a choice in a pill': (
    (on) => NothingToggleGroup<int>(
      options: const [
        NothingSegment(value: 1, label: 'Harbour'),
        NothingSegment(value: 2, label: 'Studio'),
      ],
      selected: {if (on) 1},
      onSelectionChanged: (_) {},
    ),
    find.text('Harbour'),
  ),
};

void main() {
  tearDownAll(_folders.dispose);

  for (final MapEntry(key: name, value: (piece, words)) in _pieces.entries) {
    for (final dark in const [false, true]) {
      testWidgets('$name, ${dark ? 'dark' : 'light'}', (tester) async {
        final low = <String>[];
        for (final on in const [true, false]) {
          for (final now in [!on, on]) {
            await show(
              tester,
              RepaintBoundary(
                key: _picture,
                child: NothingCard(
                  child: SizedBox(width: 380, child: piece(now)),
                ),
              ),
              width: 440,
              settle: now != on,
              theme: dark ? NothingThemeData.dark() : NothingThemeData.light(),
            );
          }
          for (var ms = 0; ms <= 200; ms += 10) {
            final box = tester
                .getRect(words)
                .shift(-tester.getTopLeft(find.byKey(_picture)));
            final contrast = await _read(tester, box);
            // What is not chosen is quiet at rest in the dark: 2.9.
            if (contrast < 2.8) {
              low.add(
                '${on ? 'on' : 'off'} $ms ms ${contrast.toStringAsFixed(1)}',
              );
            }
            await tester.pump(const Duration(milliseconds: 10));
          }
        }
        expect(low, isEmpty);
      });
    }
  }
}
