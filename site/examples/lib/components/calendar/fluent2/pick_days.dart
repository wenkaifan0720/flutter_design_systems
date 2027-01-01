import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class PickDays extends StatefulWidget {
  const PickDays({super.key});
  @override
  State<PickDays> createState() => _PickDaysState();
}

class _PickDaysState extends State<PickDays> {
  var days = {DateTime(2026, 11, 10), DateTime(2026, 11, 12)};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2Calendar.multiple(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            today: DateTime(2026, 11, 12),
            days: days,
            onDaysChanged: (next) => setState(() => days = next),
          ),
          const SizedBox(height: 12),
          Text('Days chosen: ${days.length}'),
        ],
      ),
    ),
  );
}
