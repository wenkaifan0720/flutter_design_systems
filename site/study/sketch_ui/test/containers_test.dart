import 'package:sketch_ui/sketch_ui.dart';
import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/containers.dart';

/// Sketch draws its containers in pencil on the paper: a card (the timer's
/// readout, a reading) or a list group round a group of rows. One is never
/// drawn on another; a field's or a chart's own box is a control, not a
/// container.
void main() => checkContainers(
  look: 'Sketch',
  app: (launch, repository) =>
      StintSketch(launch: launch, repository: repository),
  kind: (widget) => switch (widget) {
    SketchCard() => 'card',
    SketchListGroup() => 'frame',
    _ => null,
  },
);
