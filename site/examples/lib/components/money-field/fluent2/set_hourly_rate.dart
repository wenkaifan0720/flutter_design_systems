import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetHourlyRate extends StatefulWidget {
  const SetHourlyRate({super.key});

  @override
  State<SetHourlyRate> createState() => _SetHourlyRateState();
}

class _SetHourlyRateState extends State<SetHourlyRate> {
  RawMoney? rate = const RawMoney(8500, 'EUR');

  // What eight hours cost.
  String day(BuildContext context) => switch (rate) {
    null => 'Enter a rate',
    RawMoney(:final minorUnits, :final currency) =>
      'Eight hours: ${RawWidgetsLocalizations.of(context).formatMoney(RawMoney(minorUnits * 8, currency))}',
  };

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2FormField(
            labelText: 'Hourly rate',
            child: Fluent2MoneyField(
              value: rate,
              currencies: const ['EUR', 'GBP', 'USD'],
              onChanged: (value) => setState(() => rate = value),
            ),
          ),
          const SizedBox(height: 12),
          Text(day(context)),
        ],
      ),
    ),
  );
}
