import 'package:brutal_ui/brutal_ui.dart';
import 'package:stint_brutal/design/theme.dart' show siteStyles;
import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintBrutal(launch: launch, repository: repository),
  loadFonts: brutalLoadFonts,
  design: 'brutal_ui',
  styles: siteStyles.keys.toList(),
);
