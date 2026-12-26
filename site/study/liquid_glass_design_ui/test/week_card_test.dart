import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// Today's two figures on a Mac, in Stint's own fonts: each whole, on one line, and as far from its card's edge as its label is.
void main() {
  setUpAll(() async {
    Future<void> load(String family, List<String> files) {
      final loader = FontLoader(family);
      for (final name in files) {
        loader.addFont(File('assets/fonts/$name.ttf').readAsBytes().then(ByteData.sublistView));
      }
      return loader.load();
    }

    await load('Roboto', ['Roboto-Regular', 'Roboto-SemiBold', 'Roboto-Bold']);
    await load('NotoSansArabic', ['NotoSansArabic-400', 'NotoSansArabic-700']);
  });

  for (final language in [StintLanguage.en, StintLanguage.es, StintLanguage.ar]) {
    testWidgets('the hours this week stay in their card: ${language.name}', variant: TargetPlatformVariant.only(TargetPlatform.macOS), (tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final words = StintWords(language), hours = find.text(words.duration(945)).first;
      for (final (width, scale) in const [(1024.0, 1.0), (1062.0, 1.0), (1200.0, 1.0), (1440.0, 1.0), (1062.0, 1.35), (1440.0, 2.0)]) {
        tester.view.physicalSize = Size(width, 1200);
        final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=${language.name}&page=today&scale=$scale'));
        final settings = StintSettings(launch);
        addTearDown(settings.dispose);
        await tester.pumpWidget(
          StintLiquidGlassDesign(
            key: UniqueKey(),
            launch: launch.sharing(settings),
            repository: StintRepository(clock: () => studyMorning),
          ),
        );
        await tester.pumpAndSettle();
        final figure = tester.renderObject<RenderParagraph>(hours), at = '$width wide, words at $scale';
        expect(figure.size.width, greaterThanOrEqualTo(figure.getMaxIntrinsicWidth(double.infinity)), reason: at);
        final said = tester.getRect(hours), label = tester.getRect(find.text(words.hoursThisWeek));
        // The label has the card's width less its insets.
        expect(said.left, greaterThanOrEqualTo(label.left - .01), reason: at);
        expect(said.right, lessThanOrEqualTo(label.right + .01), reason: at);
        expect(words.arabic ? said.right : said.left, closeTo(words.arabic ? label.right : label.left, .01), reason: at);
      }
    });
  }
}
