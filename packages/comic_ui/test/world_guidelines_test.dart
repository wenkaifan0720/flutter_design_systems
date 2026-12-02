// Every gallery page, by day and by night, against Flutter's accessibility guidelines as every look reads them
// (ui_core's shared check, world_checks.dart): the 40 px finger floor and a label on every tap target.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/theme.dart';
import 'gallery_support.dart';
import 'support.dart';
import 'world_checks.dart';

void main() {
  setUpAll(loadComicFonts);

  for (final page in galleryPages) {
    for (final brightness in Brightness.values) {
      testWidgets('${page.id} by ${brightness.name} meets the guidelines', (
        tester,
      ) async {
        await pumpGalleryPage(tester, page, kitPreset, brightness);
        await expectMeetsGuidelines(tester);
      }, tags: 'goldens');
    }
  }
}
