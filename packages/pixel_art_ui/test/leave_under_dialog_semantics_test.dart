import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

// Widening a phone-wide window over a task list, then leaving through a
// dialog, changes the list while the dialog covers it: a screen reader's
// update threw where a row's button stood past the list's end
// (https://github.com/flutter/flutter/issues/195316).
void main() {
  for (final scale in [1.0, 2.0]) {
    for (var height = 500.0; height <= 1100; height += 50) {
      testWidgets('leaving a task list at ${height.toInt()}, text $scale', (
        tester,
      ) async {
        setView(tester, 1, Size(390, height));
        final page = ValueNotifier('Tasks');
        final wide = ValueNotifier(false);
        addTearDown(page.dispose);
        addTearDown(wide.dispose);
        await tester.pumpWidget(
          host(
            SizedBox.expand(
              child: _Tasks(page: page, wide: wide),
            ),
            textScale: scale,
            reduce: true,
          ),
        );
        // The window widens, and the page's panes settle a frame after it.
        tester.view.physicalSize = Size(1440, height);
        await tester.pumpAndSettle();
        wide.value = true;
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(_Tasks));
        unawaited(
          showPixelDialog<void>(
            context: context,
            builder: (context) => PixelDialog(
              title: const Text('Unsaved changes'),
              actions: [
                PixelButton(
                  onPressed: () {
                    page.value = 'Settings';
                  },
                  child: const Text('Discard'),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        // The page changes while the dialog still covers it, then the dialog goes.
        await tester.tap(find.text('Discard'));
        await tester.pump();
        expect(tester.takeException(), isNull);
        Navigator.of(context).pop();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.semantics.byPredicate(
            (node) =>
                node.getSemanticsData().label == 'Settings: actions 0' &&
                node.getSemanticsData().hasAction(SemanticsAction.tap),
          ),
          findsAtLeast(1),
        );
      });
    }
  }
}

class _Tasks extends StatelessWidget {
  const _Tasks({required this.page, required this.wide});

  final ValueNotifier<String> page;
  final ValueNotifier<bool> wide;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: page,
    builder: (context, page, _) => Semantics(
      container: true,
      explicitChildNodes: true,
      label: page,
      child: ValueListenableBuilder(
        valueListenable: wide,
        builder: (context, wide, _) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: !wide
                ? 390
                : page == 'Tasks'
                ? 420
                : 560,
            child: ListView.builder(
              itemCount: 30,
              itemBuilder: (context, i) => SizedBox(
                height: 100,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: Text('Walk the museum route, day $i')),
                    SizedBox(
                      width: wide ? 64 : 48,
                      child: Align(
                        heightFactor: 1,
                        child: PixelIconButton(
                          icon: const PixelIcon(PixelIcons.close),
                          semanticLabel: '$page: actions $i',
                          onPressed: () {},
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
