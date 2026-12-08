import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'faces.dart';
import 'support/centred_host.dart';

const Key _inRow = ValueKey('in a row');
const Key _inBar = ValueKey('in a bar');

void main() {
  testWidgets('a 32 px control lands taps across the tap floor\'s target', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      centredHost(
        MinimalIconButton(
          const Icon(LucideIcons.plus),
          semanticLabel: 'Add',
          onPressed: () => taps += 1,
        ),
      ),
    );
    final box = faceOf(tester, find.byType(MinimalIconButton));
    expect(box.height, MinimalChromeMetrics.barControl);
    final reach = (MinimalLayout.tapTargets.touch.height - box.height) / 2;
    await tester.tapAt(box.topCenter - Offset(0, reach - 1));
    expect(taps, 1);
    await tester.tapAt(box.topCenter - Offset(0, reach + 4));
    expect(taps, 1);
  });

  testWidgets('an icon button announces its label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      centredHost(
        MinimalIconButton(
          const Icon(LucideIcons.search),
          semanticLabel: 'Search',
          onPressed: () {},
        ),
      ),
    );
    expect(find.bySemanticsLabel('Search'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('an icon button is ghost in a row, outlined in a bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      centredHost(
        Column(
          children: [
            MinimalIconButton(
              const Icon(LucideIcons.plus),
              key: _inRow,
              onPressed: () {},
            ),
            MinimalAppBar(
              title: 'Today',
              large: true,
              actions: [
                MinimalIconButton(
                  const Icon(LucideIcons.search),
                  key: _inBar,
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
    // A ghost face paints nothing, so it carries no decoration at all.
    BoxDecoration? face(Key button) =>
        tester
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.descendant(
                          of: find.byKey(button),
                          matching: find.byType(Icon),
                        ),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration?;
    expect(face(_inRow)?.border, isNull);
    expect(face(_inBar)?.border, isNotNull);
  });
}
