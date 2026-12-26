import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// A Mac's heading with a note: both on one line, the note at its end; the note under the heading where they don't both fit.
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

  for (final language in [StintLanguage.en, StintLanguage.ar]) {
    testWidgets('a heading and its note: ${language.name}', variant: TargetPlatformVariant.only(TargetPlatform.macOS), (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final w = StintWords(language), layouts = <bool>{};
      for (final (width, scale) in const [(1024.0, 1.0), (1440.0, 1.0), (1024.0, 2.0), (1440.0, 2.0)]) {
        for (final (page, heading) in [('today', w.todaysPlan), ('time', w.weekTarget)]) {
          tester.view.physicalSize = Size(width, 4000);
          final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=${language.name}&page=$page&scale=$scale'));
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
          final name = find.text(heading).last, at = '$heading, $width wide, words at $scale';
          final row = find.ancestor(of: name, matching: find.byType(Wrap)).first;
          final note = find.descendant(of: row, matching: find.byType(Text)).last;
          final box = tester.getRect(row), left = tester.getRect(name), right = tester.getRect(note);
          final one = tester.renderObject<RenderParagraph>(name), other = tester.renderObject<RenderParagraph>(note);
          final natural = one.getMaxIntrinsicWidth(double.infinity) + 12 + other.getMaxIntrinsicWidth(double.infinity);
          final side = natural <= box.width;
          layouts.add(side);
          final (start, end) = language == StintLanguage.ar ? (box.right - left.right, right.left - box.left) : (left.left - box.left, box.right - right.right);
          expect(start, closeTo(0, .01), reason: at);
          if (side) {
            expect(end, closeTo(0, .01), reason: at);
            expect(left.center.dy, closeTo(right.center.dy, .51), reason: at);
          } else {
            expect(right.top, greaterThanOrEqualTo(left.bottom), reason: at);
            expect(language == StintLanguage.ar ? right.right : right.left, closeTo(language == StintLanguage.ar ? box.right : box.left, .01), reason: at);
          }
          expect(tester.takeException(), isNull, reason: at);
        }
      }
      expect(layouts, {true, false}, reason: 'both were seen');
    });
  }
}
