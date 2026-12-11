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
