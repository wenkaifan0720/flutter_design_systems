import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => GlassApp(home: home),
  toolbar: (children) => GlassToolbar(children: children),
  button: (label, onPressed) =>
      GlassButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const GlassSearchField(),
    'a slider': GlassSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': GlassSegmentedControl<int>(
      semanticLabel: 'View',
      value: 1,
      onChanged: (_) {},
      children: const {1: Text('Day'), 2: Text('Week')},
    ),
  },
);
