import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/values_heard.dart';

// On a Mac Flutter leaves out the value of what is no button, slider or field: it has to be in the name.
void main() => testValuesHeard(
  app: (home) => GlassApp(home: home),
  widgets: {
    'a progress bar': () => const SizedBox(
      width: 200,
      child: GlassProgressBar(value: .4, label: Text('Copying')),
    ),
    'a gauge': () => const GlassGauge(value: .7, semanticLabel: 'Charge'),
    'the steps of a task': () =>
        const GlassStepProgress(steps: ['Cart', 'Address', 'Pay'], index: 1),
    'page dots': () =>
        const GlassPageDots(count: 3, index: 0, semanticLabel: 'Page'),
    'a badge': () => const GlassBadge(count: 3, child: Text('Inbox')),
    'a box that is mixed': () => GlassCheckbox(
      tristate: true,
      value: null,
      semanticLabel: 'All photos',
      onChanged: (_) {},
    ),
  },
);
