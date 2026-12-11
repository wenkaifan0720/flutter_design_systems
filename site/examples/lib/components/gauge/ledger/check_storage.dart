import 'package:ledger_ui/ledger_ui.dart';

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
      SizedBox(
        width: 320,
        child: LedgerGauge(
          // The disk counts as full at 85 GB of its 100.
          ratio: used / 85,
          budgetAt: 0.85,
          startLabel: const Text('0 GB'),
          endLabel: const Text('100 GB'),
          budgetLabel: const Text('Full at 85 GB'),
          semanticLabel: 'Storage',
        ),
      ),
      LedgerButton(
        const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}
