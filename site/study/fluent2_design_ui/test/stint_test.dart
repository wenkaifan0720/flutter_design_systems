import 'package:flutter_test/flutter_test.dart';

import 'crew_checks.dart' as crew;
import 'face_line_checks.dart' as face_line;
import 'look_checks.dart' as look;
import 'pages_checks.dart' as pages;
import 'phone_checks.dart' as phone;
import 'resize_checks.dart' as resize;
import 'walk_checks.dart' as walk;

/// All that is asked of this edition, in one file: what every file begins with,
/// the app and its typefaces, is made once.
void main() {
  group('crew:', crew.main);
  group('face line:', face_line.main);
  group('look:', look.main);
  group('pages:', pages.main);
  group('phone:', phone.main);
  group('resize:', resize.main);
  group('walk:', walk.main);
}
