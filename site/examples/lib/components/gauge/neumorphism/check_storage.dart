import 'package:neumorphism_ui/neumorphism_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100: fine below 60, a warning to 85, full past it.
  double used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      NeumorphicGauge(
        value: used,
        max: 100,
        figure: '${used.round()} GB',
        name: 'Storage',
        note: used > 85
            ? 'Full'
            : used > 60
            ? 'Running low'
            : null,
      ),
      NeumorphicButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
