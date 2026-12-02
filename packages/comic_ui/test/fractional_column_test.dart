// ignore_for_file: avoid_relative_lib_imports
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/presets/noir_pulp.dart';

void main() {
  testWidgets(
    'a tier preserves the natural height of nested fractional columns',
    (tester) async {
      const natural = 519.4;
      const rows = ValueKey('rows');
      await tester.pumpWidget(
        const ComicApp(
          home: SingleChildScrollView(
            child: ComicTier(
              children: [
                ComicColumn(
                  children: [
                    SizedBox(height: 10.4),
                    ComicGrow(
                      child: ComicColumn(
                        children: [
                          SizedBox(height: 20),
                          ComicGrow(
                            child: Column(
                              key: rows,
                              children: [
                                SizedBox(height: 250.2),
                                SizedBox(height: 269.2),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(rows)).height,
        greaterThanOrEqualTo(natural - 1e-6),
      );
    },
  );
  for (final brightness in Brightness.values) {
    testWidgets(
      'Noir pulp activity panels fit at 390 px and 200% by ${brightness.name}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
        final theme = noirPulp.theme(brightness);
        await tester.pumpWidget(
          ComicApp(
            theme: theme,
            darkTheme: theme,
            brightness: brightness,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: SingleChildScrollView(
              child: ComicTier(
                phone: ComicTierLayout.stack,
                children: [
                  ComicColumn(
                    gap: 10.4,
                    children: [
                      const Text('Today'),
                      ComicPanel(
                        caption: const Text('Recent activity'),
                        child: Column(
                          children: [
                            for (var i = 0; i < 6; i++)
                              ComicListTile(
                                isFirst: i == 0,
                                title: const Text('Updated the plan'),
                                subtitle: const Text('Review the next release'),
                                trailing: const Text('1h'),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Text('Later'),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(ComicListTile), findsNWidgets(6));
      },
    );
  }
}
