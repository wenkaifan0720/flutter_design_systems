// ui_core_test 2.2.0's renames, as an app wrote them before. dart fix turns
// this file into ui_core_test_220.dart.expect.
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  const overflow = DesignOverflowCheck(look: 'Mine');
  const targets = DesignTapTargetCheck(look: 'Mine', tolerance: 2);
  print(overflow.look);
  print(targets.look);
  const report = DesignReport('Mine', []);
  print(report.isAligned);
  print(report.look);
  print(DesignPalette.briefs);
}
