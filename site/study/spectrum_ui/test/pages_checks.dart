import 'package:spectrum_ui/spectrum_ui.dart' show spectrumLoadFonts;
import 'package:stint_spectrum/stint_spectrum.dart';

import '../../stint_core/test/support/pages.dart';

void main() {
  const toast = "a toast's parts stand as far apart as the original's";
  checkPages(
    design: 'spectrum_ui',
    app: (launch, repository) =>
        StintSpectrum(launch: launch, repository: repository),
    loadFonts: spectrumLoadFonts,
    sizesUnless: const {
      ' between "The new names stay" and "Undo"': toast,
      '"The new names stay" stands -': toast,
      'SpectrumDatePicker with a sign is ':
          "the parts of a date are as high as the field they are written in, the "
          "key at its end has the field's room round it",
      '"System" is 14 beside "Weekly target" of 18':
          'the two stand in two columns: a choice in the first, a title in the '
          'second',
    },
    fieldGlow: (6, 'the ring of light round the field an agent is asked in'),
  );
}
