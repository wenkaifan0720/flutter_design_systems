// Round 2 of the state audit (A3): a finger held on Cyberdeck's links,
// page chips, disclosure and tree rows, and the page chips by night.
import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.dark,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      CyberdeckApp(
        brightness: brightness,
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What a finger held on [on] for 300 ms paints in [of], against before.
Future<PaintChange> _held(WidgetTester tester, Finder of, Finder on) async {
  final rest = await paintOf(tester, of);
  final finger = await tester.startGesture(
    tester.getCenter(on),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  final down = await paintOf(tester, of);
  await finger.up();
  await tester.pumpAndSettle();
  return down.since(rest);
}

class _Tree extends StatefulWidget {
  const _Tree();
  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  final folders = RawTreeController<String>(
    roots: const ['Files', 'Notes'],
    childrenOf: (folder) => const [],
  );
  @override
  void dispose() {
    folders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CyberdeckTreeView<String>(
    semanticLabel: 'Folders',
    controller: folders,
    labelOf: (folder) => folder,
  );
}

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;

    testWidgets('a finger held on a breadcrumb link draws its press ($by)', (
      tester,
    ) async {
      await _show(
        tester,
        CyberdeckBreadcrumb(
          items: [
            CyberdeckBreadcrumbItem(
              label: const Text('Shelf'),
              onPressed: () {},
            ),
            const CyberdeckBreadcrumbItem(label: Text('Dune')),
          ],
        ),
        brightness: brightness,
      );
      final link = find.text('SHELF').evaluate().isEmpty
          ? find.text('Shelf')
          : find.text('SHELF');
      final change = await _held(tester, link, link);
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets('a finger held on a page chip draws its press ($by)', (
      tester,
    ) async {
      await _show(
        tester,
        CyberdeckPagination(page: 1, pageCount: 5, onPageChanged: (_) {}),
        brightness: brightness,
      );
      final chip = find.text('03');
      final change = await _held(tester, chip, chip);
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets("a finger held on a disclosure's header draws its press "
        '($by)', (tester) async {
      await _show(
        tester,
        const CyberdeckDisclosure(title: Text('Notes'), child: Text('Kept')),
        brightness: brightness,
      );
      final change = await _held(
        tester,
        find.byType(CyberdeckDisclosure),
        find.byType(CyberdeckDisclosure),
      );
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets('a finger held on a tree row draws its press ($by)', (
      tester,
    ) async {
      await _show(tester, const _Tree(), brightness: brightness);
      final row = find.text('Notes');
      final change = await _held(
        tester,
        find.byType(CyberdeckTreeView<String>),
        row,
      );
      expect(change.drawn, isTrue, reason: '$change');
    });
  }

  testWidgets('a page chip under the pointer lifts by night as by day', (
    tester,
  ) async {
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: const Offset(1, 1));
    addTearDown(pointer.removePointer);
    final change = <Brightness, PaintChange>{};
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await _show(
        tester,
        CyberdeckPagination(page: 1, pageCount: 5, onPageChanged: (_) {}),
        brightness: brightness,
      );
      await pointer.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      final chip = find.text('03');
      final rest = await paintOf(tester, chip);
      await pointer.moveTo(tester.getCenter(chip));
      await tester.pumpAndSettle();
      change[brightness] = (await paintOf(tester, chip)).since(rest);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
    final day = change[Brightness.light]!, night = change[Brightness.dark]!;
    expect(day.drawn, isTrue, reason: '$day');
    expect(night.drawn, isTrue, reason: '$night');
    expect(
      night.mean,
      greaterThanOrEqualTo(0.75 * day.mean),
      reason: '$day / $night',
    );
  });
}
