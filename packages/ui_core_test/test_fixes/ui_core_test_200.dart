// Each change ui_core_test 2.0.0 makes that dart fix can make, used once; dart fix makes it (ui_core_test_200.dart.expect).
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/ui_core_test.dart';

DesignAlignmentReport report(String look) => DesignAlignmentReport(look, []);

String said(DesignAlignmentError error) => error.toString();

Widget wrapped(DesignAlignmentTheme wrap, BuildContext context) =>
    wrap(context, const SizedBox());

const contrast = DesignContrastCheck(
  look: 'Mine',
  wordsFloor: 2.6,
  iconsFloor: 1.9,
  hintFloor: 1.7,
  wordsBar: 4.5,
  largeWordsBar: 3,
  iconsBar: 3,
);
