import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => ComicApp(home: home),
  controls: {
    'radios': () => ComicRadioGroup<String>(
      labelText: 'Delivery method',
      groupValue: 'Pickup',
      options: const [
        ComicRadio('Pickup', 'Pickup'),
        ComicRadio('Courier', 'Courier'),
      ],
      onChanged: (_) {},
    ),
    'segments': () => ComicSegmentedButton<String>(
      segments: const [
        ComicButtonSegment('Week', 'Week'),
        ComicButtonSegment('Month', 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
