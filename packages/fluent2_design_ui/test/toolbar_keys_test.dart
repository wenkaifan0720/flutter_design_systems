import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawToolbar;
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => Fluent2App(home: home),
  toolbar: (children) => RawToolbar(
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  ),
  button: (label, onPressed) =>
      Fluent2Button(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': Fluent2SearchBox(hintText: 'Search', onChanged: (_) {}),
    'a slider': Fluent2Slider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': Fluent2SegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        Fluent2ButtonSegment(1, 'Day'),
        Fluent2ButtonSegment(2, 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
