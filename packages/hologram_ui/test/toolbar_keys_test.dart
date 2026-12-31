import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => HologramApp(home: home),
  toolbar: (children) => HologramToolbar(children: children),
  button: (label, onPressed) =>
      HologramButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const HologramSearchField(hintText: 'Search'),
    'a slider': HologramSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': HologramSegmentedButton<int>(
      semanticLabel: 'View',
      options: const [
        HologramToggleOption(value: 1, label: 'Day'),
        HologramToggleOption(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
