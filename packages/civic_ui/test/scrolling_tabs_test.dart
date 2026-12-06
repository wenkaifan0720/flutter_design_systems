import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  setUpAll(civicLoadFonts);
  const title = 'Supplier reconciliation history';
  for (final direction in TextDirection.values) {
    testWidgets(
      'a long selected tab starts inside the strip in ${direction.name}',
      (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(780, 1688);
        addTearDown(tester.view.reset);
        final selected = ValueNotifier(1);
        addTearDown(selected.dispose);
        await tester.pumpWidget(
          CivicApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: Directionality(textDirection: direction, child: child!),
            ),
            home: Center(
              child: ValueListenableBuilder<int>(
                valueListenable: selected,
                builder: (context, index, _) => CivicTabBar(
                  tabs: const [
                    CivicTab(label: Text('Start')),
                    CivicTab(label: Text(title)),
                    CivicTab(label: Text('End')),
                  ],
                  selectedIndex: index,
                  onTap: (value) => selected.value = value,
                ),
              ),
            ),
          ),
        );
        Future<void> visible(String label, {required bool abbreviated}) async {
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final viewport = tester.getRect(
            find
                .descendant(
                  of: find.byType(RawTabBar),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          final words = find
              .byWidgetPredicate(
                (w) =>
                    w is RichText &&
                    w.text.toPlainText().toLowerCase() == label.toLowerCase(),
              )
              .last;
          final p = tester.renderObject<RenderParagraph>(words);
          final first = p.getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          );
          expect(first, isNotEmpty);
          final x = p.localToGlobal(first.first.toRect().center).dx;
          expect(x, inInclusiveRange(viewport.left, viewport.right));
          expect(
            tester.getRect(words).left,
            greaterThanOrEqualTo(viewport.left - .5),
          );
          expect(
            tester.getRect(words).right,
            lessThanOrEqualTo(viewport.right + .5),
          );
          expect(p.textDirection, TextDirection.ltr);
          expect(p.didExceedMaxLines, abbreviated);
          if (abbreviated) expect(p.overflow, TextOverflow.ellipsis);
        }

        await visible(title, abbreviated: true);
        selected.value = 2;
        await visible('End', abbreviated: false);
        selected.value = 1;
        await visible(title, abbreviated: true);
      },
    );
  }
  testWidgets(
    'both short names can be read in the narrow preview at large text',
    (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(780, 1688);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CivicApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          home: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: CivicTabBar(
                tabs: const [
                  CivicTab(label: Text('Overview')),
                  CivicTab(label: Text('Activity')),
                ],
                selectedIndex: 0,
                onTap: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final view = tester.getRect(
        find
            .descendant(
              of: find.byType(RawTabBar),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      for (final title in ['Overview', 'Activity']) {
        final words = find.text(title).last;
        final box = tester.getRect(words);
        expect(box.left, greaterThanOrEqualTo(view.left - 0.5), reason: title);
        expect(box.right, lessThanOrEqualTo(view.right + 0.5), reason: title);
        final p = tester.renderObject<RenderParagraph>(words);
        final first = p.getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 1),
        );
        expect(first, isNotEmpty, reason: title);
        expect(p.didExceedMaxLines, isFalse, reason: title);
      }
    },
  );
  testWidgets(
    'a strip of plain names spends the room between them before it scrolls',
    (tester) async {
      const names = ['Overview', 'Activity', 'Files', 'Settings'];
      Future<ScrollPosition> strip(double width) async {
        await tester.pumpWidget(
          CivicApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: CivicTabBar(
                  tabs: [for (final n in names) CivicTab(label: Text(n))],
                  selectedIndex: 0,
                  onTap: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        return tester
            .state<ScrollableState>(
              find
                  .descendant(
                    of: find.byType(RawTabBar),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position;
      }

      // The names at their padding, side by side.
      await strip(2000);
      final full = tester
          .getSize(
            find
                .descendant(
                  of: find.byType(RawTabBar),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .width;
      // A little narrower: the padding gives way, nothing scrolls, every
      // name is whole.
      var position = await strip(full - 3.0 * 2 * names.length);
      expect(position.maxScrollExtent, 0);
      for (final n in names) {
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(n).last)
              .didExceedMaxLines,
          isFalse,
          reason: n,
        );
      }
      // Past the floor of the padding, the strip scrolls.
      position = await strip(full - 10.0 * 2 * names.length);
      expect(position.maxScrollExtent, greaterThan(0));
    },
  );
}
