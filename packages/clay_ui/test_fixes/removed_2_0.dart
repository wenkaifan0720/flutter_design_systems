// What clay_ui 2.0.0 removes and `dart fix --apply` moves: removed_2_0.dart
// calls it as before, removed_2_0.dart.expect as after.
import 'package:clay_ui/clay_ui.dart';

void calls() {
  final targets = ClayTheme.tapTargets;
  print(targets);
}
