import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/containers.dart';

/// Pixel's containers are its windows: a group of rows, a reading, the
/// timer's readout. None may stand in another; a field's or a chart's well
/// is a control, not a container.
void main() => checkContainers(
  look: 'Pixel',
  app: (launch, repository) =>
      StintPixelArt(launch: launch, repository: repository),
  kind: (widget) => widget is PixelCard ? 'window' : null,
  padding: (widget) =>
      widget is PixelCard ? EdgeInsets.all(widget.padding.toDouble()) : null,
);
