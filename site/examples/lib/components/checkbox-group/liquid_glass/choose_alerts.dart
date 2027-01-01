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
