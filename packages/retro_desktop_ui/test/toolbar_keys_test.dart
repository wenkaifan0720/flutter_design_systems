import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => RetroDesktopApp(home: home),
  toolbar: (children) => RetroDesktopToolbar(children: children),
  button: (label, onPressed) =>
      RetroDesktopButton(Text(label), onPressed: onPressed),
  controls: {
    'a search field': const RetroDesktopSearchField(hintText: 'Search'),
    'a slider': RetroDesktopSlider(
      value: 0.5,
      label: const Text('Size'),
      onChanged: (_) {},
    ),
    'segments': RetroDesktopSegmentedButton<int>(
      label: const Text('View'),
      segments: const [
        RetroDesktopButtonSegment(1, 'Day'),
        RetroDesktopButtonSegment(2, 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
