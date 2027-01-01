import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'roboto.dart';

// A segmented control is as high in Arabic as in English, whose letters come from a font with a far lower line.
void main() {
  setUpAll(() async {
    await loadRoboto();
    final loader = FontLoader('Arabic for tests')
      ..addFont(
        File('../civic_ui/assets/fonts/NotoSansArabic-400.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    await loader.load();
  });

  for (final (where, platform, desk, bar) in const [
    ('on an iPhone', TargetPlatform.iOS, false, false),
    ("with a Mac's sizes", TargetPlatform.macOS, true, false),
    ("in a Mac's bar", TargetPlatform.macOS, true, true),
  ]) {
    testWidgets('Arabic words leave it as high as it is, $where', (t) async {
      Future<(Size, double)> sizeOf(List<String> words) async {
        final control = GlassSegmentedControl<int>(
          value: 0,
          onChanged: (_) {},
          tabs: bar,
          children: {for (final (i, word) in words.indexed) i: Text(word)},
        );
        final page = bar
            ? Align(
                alignment: Alignment.topCenter,
                child: GlassNavigationBar(title: control),
              )
            : Center(child: control);
        await t.pumpWidget(
          GlassApp(
            builder: (context, child) => DefaultTextStyle.merge(
              style: const TextStyle(
                fontFamily: roboto,
                fontFamilyFallback: ['Arabic for tests'],
              ),
              child: child!,
            ),
            home: desk ? GlassSizes.desktop(child: page) : page,
          ),
        );
        await t.pumpAndSettle();
        final control_ = t.getRect(find.byType(GlassSegmentedControl<int>)),
            word = t.getRect(find.text(words.first).first);
        return (control_.size, word.center.dy - control_.center.dy);
      }

      final (latin, _) = await sizeOf(['Low', 'Normal', 'High']);
      final (arabic, off) = await sizeOf(['منخفضة', 'عادية', 'عالية']);
      expect(arabic.height, latin.height);
      expect(off, closeTo(0, 1));
    }, variant: TargetPlatformVariant.only(platform));
  }
}
