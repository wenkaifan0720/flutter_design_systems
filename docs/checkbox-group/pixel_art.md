# Checkbox group in Pixel

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/pixel_art.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/pixel_art.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/pixel_art.md) for a single yes or no.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose alerts

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  static const options = ['Orders', 'Messages', 'Offers'];
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelCheckboxGroup(
          legendText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          children: [
            PixelCheckbox(
              tristate: true,
              value: alerts.length == options.length
                  ? true
                  : alerts.isEmpty
                  ? false
                  : null,
              label: const Text('All alerts'),
              onChanged: (_) => setState(
                () => alerts = alerts.length == options.length
                    ? {}
                    : {...options},
              ),
            ),
            for (final option in options)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: PixelGrid.of(context).art(14),
                ),
                child: PixelCheckbox(
                  value: alerts.contains(option),
                  label: Text(option),
                  onChanged: (next) => setState(
                    () => alerts = next == true
                        ? {...alerts, option}
                        : alerts.difference({option}),
                  ),
                ),
              ),
          ],
        ),
        const PixelGapY(6),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${options.where(alerts.contains).join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `legendText`: The legend: the question the boxes answer.
- `helperText`: Says what to choose, under the boxes.
- `errorText`: Says what to fix, in the danger colour, in place of the help; every checkbox in the group shows the error.
- `children`: Its checkboxes, 4 art pixels apart: here All alerts, mixed while some are checked, over Orders, Messages and Offers.
- `required`: Whether a choice is required: a star after the legend, and said.
- `enabled`: Whether its words read as on; the checkboxes turn off on their own.

API: [PixelCheckboxGroup](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
