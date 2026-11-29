import 'package:flutter/widgets.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  int step = 0;
  static const steps = ['Cart', 'Address', 'Review'];
  static const stages = [
    CyberdeckStep(label: 'Cart'),
    CyberdeckStep(label: 'Address'),
    CyberdeckStep(label: 'Review'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckStepProgress(steps: stages, currentStep: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
