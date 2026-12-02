import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  setUpAll(glossLoadFonts);
  for (final mode in Brightness.values) {
    testWidgets(
      'porcelain finishes in ${mode.name}',
      (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(1000, 1160);
        addTearDown(tester.view.reset);
        final base = GlossThemeData.jade(mode);
        await tester.pumpWidget(
          GlossApp(
            theme: base,
            darkTheme: base,
            brightness: mode,
            home: RepaintBoundary(
              key: const ValueKey('finishes'),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final (label, glaze, depth, texture) in [
                    ('Matte', GlossGlaze.matte, .5, GlossPageTexture.linen),
                    ('Satin', GlossGlaze.satin, .8, GlossPageTexture.brushed),
                    ('Glossy', GlossGlaze.glossy, 1.0, GlossPageTexture.plain),
                    (
                      'Candy',
                      GlossGlaze.candy,
                      1.5,
                      GlossPageTexture.pinstripes(),
                    ),
                  ])
                    GlossTheme(
                      data: base.copyWith(
                        glaze: glaze,
                        wellDepth: depth,
                        pageTexture: texture,
                      ),
                      child: texture.page(
                        base.colors.page,
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  GlossButton.filled(
                                    onPressed: () {},
                                    child: Text(label),
                                  ),
                                  GlossCheckbox(value: true, onChanged: (_) {}),
                                  GlossRadio<int>(
                                    value: 1,
                                    groupValue: 1,
                                    onChanged: (_) {},
                                  ),
                                  const Expanded(
                                    child: GlossTextField(
                                      hintText: 'Porcelain',
                                    ),
                                  ),
                                ],
                              ),
                              const GlossWell(
                                children: [
                                  GlossListTile(
                                    title: Text('Glazed insert'),
                                    selected: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const ValueKey('finishes')),
          matchesGoldenFile('goldens/options/finishes_${mode.name}.png'),
        );
      },
      tags: const ['goldens'],
      skip: !autoUpdateGoldenFiles && !Directory('test/goldens').existsSync(),
    );
  }
}
