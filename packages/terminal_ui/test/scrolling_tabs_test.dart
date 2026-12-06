import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  setUpAll(termLoadFonts);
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
          TermApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: Directionality(textDirection: direction, child: child!),
            ),
            home: Center(
              child: ValueListenableBuilder<int>(
                valueListenable: selected,
                builder: (context, index, _) => TermTabBar(
                  tabs: const [Text('Start'), Text(title), Text('End')],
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
    'in the narrow preview at large text the chosen name is whole and the '
    'strip scrolls between its marks',
    (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(780, 1688);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TermApp(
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
              child: TermTabBar(
                tabs: const [Text('Overview'), Text('Activity')],
                selectedIndex: 0,
                onTap: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final bar = tester.getRect(find.byType(RawTabBar));
      final view = tester.getRect(
        find
            .descendant(
              of: find.byType(RawTabBar),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      // The two names overrun the line: the strip keeps its marks' cells.
      expect(view.width, lessThan(bar.width));
      final words = find.text('Overview').last;
      final box = tester.getRect(words);
      expect(box.left, greaterThanOrEqualTo(view.left - 0.5));
      expect(box.right, lessThanOrEqualTo(view.right + 0.5));
      expect(
        tester.renderObject<RenderParagraph>(words).didExceedMaxLines,
        isFalse,
      );
    },
  );
}
