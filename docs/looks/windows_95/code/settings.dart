import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:stint_core/stint_core.dart';

/// What a reader can change in Windows 95, beside its palettes.
final siteSettings = LookSettings<Win95ThemeData>([
  LookSlider(
    id: 'pixelSize',
    name: 'Pixel size',
    from: 1,
    to: 2,
    step: .25,
    unit: ' px',
    read: (theme) => theme.pixelSize,
    set: (theme, value) => theme.copyWith(pixelSize: value),
  ),
]);
