import 'package:civic_ui/civic_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});
  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicMeter(
        label: Text('People in the room'),
        value: people.toDouble(),
        max: 8,
        high: 6,
        valueLabel: '$people of 8 places taken',
      ),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: () =>
              setState(() => people = people == 8 ? 0 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ),
    ],
  );
}
