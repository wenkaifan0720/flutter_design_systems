import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'roboto.dart';

// An empty field is as high with an Arabic or a Thai hint as with an English one, and as high as with words in it, also in an app with a font of
// its own, whose Arabic and Thai letters come from another font with a higher line.
void main() {
  const arabicFont = 'Arabic for tests', thaiFont = 'Thai for tests';
  // The Mac's own; the other fonts for tests have no Thai.
  final thai = File('/System/Library/Fonts/ThonburiUI.ttc');
  final hints = ['المواد', if (thai.existsSync()) 'ที่อยู่'];

  setUpAll(() async {
    await loadRoboto();
    for (final (name, file) in [
      (arabicFont, File('../civic_ui/assets/fonts/NotoSansArabic-400.ttf')),
      if (thai.existsSync()) (thaiFont, thai),
    ]) {
      final loader = FontLoader(name)
        ..addFont(file.readAsBytes().then(ByteData.sublistView));
      await loader.load();
    }
  });

  final fields = <String, Widget Function(String hint)>{
    'a text field': (h) => GlassTextField(hintText: h),
    'a text field of several lines': (h) =>
        GlassTextField(hintText: h, maxLines: 3),
    'a password field': (h) => GlassPasswordField(hintText: h),
    'a search field': (h) => GlassSearchField(hintText: h),
    'a composer': (h) => GlassComposer(hintText: h, onSend: (_) {}),
  };

  for (final desk in [false, true]) {
    for (final MapEntry(key: name, value: field) in fields.entries) {
      testWidgets(
        '$name keeps its height in Arabic and Thai${desk ? ', on a Mac' : ''}',
        (t) async {
          Future<double> high(String hint, [String typed = '']) async {
            final app = GlassApp(
              builder: (context, child) => DefaultTextStyle.merge(
                style: const TextStyle(
                  fontFamily: roboto,
                  fontFamilyFallback: [arabicFont, thaiFont],
                ),
                child: child!,
              ),
              home: Align(
                alignment: Alignment.topCenter,
                child: KeyedSubtree(
                  key: const ValueKey('it'),
                  child: field(hint),
                ),
              ),
            );
            await t.pumpWidget(
              desk
                  ? GlassSizes.desktop(key: UniqueKey(), child: app)
                  : GlassSizes.touch(key: UniqueKey(), child: app),
            );
            if (typed != '') {
              await t.enterText(find.byType(EditableText), typed);
            }
            await t.pump(const Duration(seconds: 1));
            await t.pump(const Duration(seconds: 1));
            return t.getSize(find.byKey(const ValueKey('it'))).height;
          }

          final english = await high('Paper');
          for (final hint in hints) {
            expect(await high(hint), moreOrLessEquals(english, epsilon: .01));
            expect(
              await high(hint, hint),
              moreOrLessEquals(english, epsilon: .01),
            );
          }
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 1));
        },
        variant: TargetPlatformVariant.only(
          desk ? TargetPlatform.macOS : TargetPlatform.iOS,
        ),
      );
    }
  }
}
