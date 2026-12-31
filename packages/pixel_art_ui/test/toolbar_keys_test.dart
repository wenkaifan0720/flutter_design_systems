import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => PixelApp(home: home),
  toolbar: (children) => PixelToolbar(children: children),
  button: (label, onPressed) =>
      PixelButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const PixelSearchField(hintText: 'Search'),
    'a slider': PixelSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': PixelSegmentedButton<int>(
      semanticLabel: 'View',
      options: const [
        PixelToggleOption(value: 1, label: 'Day'),
        PixelToggleOption(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
