import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:stint_spectrum/stint_spectrum.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintSpectrum(launch: launch, repository: repository),
    loadFonts: spectrumLoadFonts,
  );
}
