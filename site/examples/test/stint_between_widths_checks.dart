// Today keeps inside a window of any width between the sizes the other tests look
// at, in every language: Pixel measured its timer in Latin digits, and in Arabic,
// from 1300 to 1384 px, the strip at its foot ran out of the window.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';
import 'open_plain.dart';

void main() {
  setUpAll(loadRoboto);

  for (final look in looks) {
    testWidgets('$look: Today fits every width', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final language in StintLanguage.values) {
        tester.view.physicalSize = const Size(900, 1000);
        final app = await tester.runAsync(
          () => openPlain(
            look,
            StintLaunch(place: Place.today, language: language),
          ),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        // One of the languages at each width, and another at the next.
        final from = 900.0 + language.index * 20;
        for (var width = from; width <= 1500; width += 80) {
          tester.view.physicalSize = Size(width, 1000);
          await tester.pump(const Duration(milliseconds: 200));
          expect(
            tester.takeException(),
            isNull,
            reason: '$width wide, ${language.name}',
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
