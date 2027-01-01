// The spinner over a picture that is still being sent, on a phone.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ant_design_ui/src/parts/spin.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final highContrast in [false, true]) {
    testWidgets('it is white on its dark layer'
        '${highContrast ? ', with high contrast too' : ''}', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(highContrast: highContrast);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await show(
        tester,
        const AntUploadPictures(
          files: [
            AntUploadFile(
              name: 'Harbour.mov',
              status: AntUploadStatus.uploading,
            ),
          ],
          addLabel: 'Upload',
        ),
        theme: AntThemeData.light(device: AntDevice.mobile),
        settle: false,
      );
      expect(
        tester.widget<AntRing>(find.byType(AntRing)).color,
        const Color(0xFFFFFFFF),
      );
    });
  }
}
