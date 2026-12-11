import 'package:studio_ui/studio_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioCheckboxGroup<String>(
          labelText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: const ['Orders', 'Messages', 'Offers'],
          labelOf: (option) => option,
          selectAllLabel: 'All alerts',
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) => Text(
            alerts.isEmpty
                ? 'No alerts chosen'
                : 'Alerts: ${[
                    for (final option in const ['Orders', 'Messages', 'Offers'])
                      if (alerts.contains(option)) option,
                  ].join(', ')}',
            style: StudioTheme.of(context).textTheme.body
                .copyWith(color: StudioTheme.of(context).colors.legend),
          ),
        ),
      ],
    ),
  );
}
