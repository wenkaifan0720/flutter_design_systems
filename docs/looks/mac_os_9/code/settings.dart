import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:stint_core/stint_core.dart';

/// What a reader can change in Mac OS 9, beside its palettes.
final siteSettings = LookSettings<MacOs9ThemeData>([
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
