import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// On a phone that folds an alert stands in one half, as Apple's: the trailing one of a book, the upper one on a table.
void main() {
  SceneBinding.instance;
  const book = Size(951, 669), table = Size(669, 951);

  for (final (name, size, fold, direction, half) in const [
    (
      'the trailing half of a book',
      book,
      Rect.fromLTWH(455.5, 0, 40, 669),
      TextDirection.ltr,
      Rect.fromLTRB(495.5, 0, 951, 669),
    ),
    (
      'the trailing half of a book, right to left',
      book,
      Rect.fromLTWH(455.5, 0, 40, 669),
      TextDirection.rtl,
      Rect.fromLTRB(0, 0, 455.5, 669),
    ),
    (
      'the upper half on a table',
      table,
      Rect.fromLTWH(0, 455.5, 669, 40),
      TextDirection.ltr,
      Rect.fromLTRB(0, 0, 669, 455.5),
    ),
  ]) {
    testWidgets('an alert stands in $name', (t) async {
      await ready(t, size: size);
      late BuildContext page;
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            displayFeatures: [
              DisplayFeature(
                bounds: fold,
                type: DisplayFeatureType.fold,
                state: DisplayFeatureState.postureHalfOpened,
              ),
            ],
          ),
          child: GlassApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      final answer = showGlassAlert(
        page,
        title: 'Delete this photograph?',
        actions: [
          GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
          GlassAlertAction(label: 'Delete', onPressed: () {}),
        ],
      );
      await t.pumpAndSettle();
      final panel = [
        for (final words in ['Delete this photograph?', 'Cancel', 'Delete'])
          t.getRect(find.text(words)),
      ].reduce((a, b) => a.expandToInclude(b));
      expect(half.expandToInclude(panel), half);
      expect(panel.center.dx, closeTo(half.center.dx, 40));
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await answer;
      await t.pumpWidget(const SizedBox());
    });
  }
}
