import 'package:flutter_test/flutter_test.dart';

import 'arrangement_checks.dart' as arrangement;
import 'crew_checks.dart' as crew;
import 'look_checks.dart' as look;
import 'message_grows_checks.dart' as message_grows;
import 'pages_checks.dart' as pages;
import 'phone_checks.dart' as phone;
import 'resize_checks.dart' as resize;
import 'walk_checks.dart' as walk;

/// All that is asked of this edition, in one file: what every file begins with,
/// the app and its typefaces, is made once.
void main() {
  group('arrangement:', arrangement.main);
  group('crew:', crew.main);
  group('look:', look.main);
  group('message grows:', message_grows.main);
  group('pages:', pages.main);
  group('phone:', phone.main);
  group('resize:', resize.main);
  group('walk:', walk.main);
}
