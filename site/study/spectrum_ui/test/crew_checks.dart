import 'package:spectrum_ui/spectrum_ui.dart' show spectrumLoadFonts;
import 'package:stint_spectrum/stint_spectrum.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'spectrum_ui',
  app: (launch, repository) =>
      StintSpectrum(launch: launch, repository: repository),
  loadFonts: spectrumLoadFonts,
);
