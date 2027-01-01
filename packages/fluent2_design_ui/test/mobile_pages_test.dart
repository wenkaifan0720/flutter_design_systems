// Every gallery page in the phone's design, on iOS and Android, at the normal
// and at twice the text, with nothing standing past its row or its column, as
// ui_core_test's DesignOverflowCheck reads them.
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2Device;
import 'package:ui_core_test/ui_core_test.dart';

// The gallery is the example app; a test reads its presets from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/theme.dart' show kitPreset;
import 'gallery_support.dart';

void main() {
  setUpAll(() async {
    await loadFluent2TestFonts();
    await loadPhoneStandInFonts();
  });

  for (final page in galleryPages) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets(
        "${page.id} in the phone's design at ${scale.round()}x text",
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpGalleryPage(
            tester,
            page,
            kitPreset,
            Brightness.light,
            device: Fluent2Device.mobile,
          );
          expect(tester.takeException(), isNull);
          final report = const DesignOverflowCheck(label: 'fluent2')
              .check(tester.element(find.byType(Navigator).first));
          expect(report.problems, isEmpty);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.iOS,
          TargetPlatform.android,
        }),
      );
    }
  }
}
