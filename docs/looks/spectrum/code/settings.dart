import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:stint_core/stint_core.dart' show LookChoice, LookSettings;

/// What the documentation lets a reader change in Spectrum.
final siteSettings = LookSettings<SpectrumThemeData>([
  LookChoice(
    id: 'scale',
    name: 'Scale',
    options: const {'auto': 'By input', 'medium': 'Medium', 'large': 'Large'},
    read: (theme) => theme.scale?.name ?? 'auto',
    set: (theme, value) => value == 'auto'
        ? theme
        : theme.copyWith(scale: SpectrumScale.values.byName(value)),
  ),
]);
