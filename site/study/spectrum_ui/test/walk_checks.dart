import 'package:spectrum_ui/spectrum_ui.dart' show spectrumLoadFonts;
import 'package:stint_spectrum/design/theme.dart' show siteStyles;
import 'package:stint_spectrum/stint_spectrum.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintSpectrum(launch: launch, repository: repository),
  loadFonts: spectrumLoadFonts,
  design: 'spectrum_ui',
  styles: siteStyles.keys.toList(),
);
