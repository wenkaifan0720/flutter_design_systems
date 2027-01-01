# Checkbox group in Liquid Glass

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/liquid_glass.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/liquid_glass.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/liquid_glass.md) for a single yes or no.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose alerts

Liquid Glass has no checkbox group. The example is a mixed box above its options, as in the settings of a Mac.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _options = ['Orders', 'Messages', 'Offers'];

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) {
    final all = alerts.length == _options.length;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          // The group already announces its name.
          const ExcludeSemantics(
            child: Text(
              'Send me alerts about',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          GlassCheckbox(
            label: const Text('All alerts'),
            tristate: true,
            value: all ? true : (alerts.isEmpty ? false : null),
            onChanged: (_) => setState(() => alerts = all ? {} : {..._options}),
          ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Send me alerts about',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                for (final option in _options)
                  Padding(
                    // Each box begins under the words of the one they belong to.
                    padding: EdgeInsetsDirectional.only(
                      start: GlassDevice.of(context) == GlassDevice.desktop
                          ? 21
                          : 30,
                    ),
                    child: GlassCheckbox(
                      label: Text(option),
                      value: alerts.contains(option),
                      onChanged: (on) => setState(
                        () => on == true
                            ? alerts.add(option)
                            : alerts.remove(option),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            alerts.isEmpty
                ? 'Choose at least one alert.'
                : 'Alerts: ${[for (final option in _options)
                    if (alerts.contains(option)) option].join(', ')}',
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `value`: Checked (true), clear (false) or mixed (null, with `tristate`).
- `onChanged`: Called with the new value when it is tapped: true for a clear or a mixed box, false for a checked one.
- `tristate`: Whether `value` may be null, drawn mixed.
- `label`: The label, after the box.

API: [GlassCheckbox](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCheckbox-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is a Tab stop, the one for all of them first. Space checks or clears it.
- **Screen readers.** The group is read with its question and its help or error. Each box is read with its label and whether it is checked, and the one for all as mixed while only some are.
- **Direction and type.** Each box is at the start of its label, on the right in right-to-left text. Long labels wrap beside it.
