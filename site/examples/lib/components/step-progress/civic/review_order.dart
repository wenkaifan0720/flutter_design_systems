import 'package:civic_ui/civic_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  static const steps = ['Cart', 'Address', 'Review'];
  int step = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicStepIndicator(steps: steps, currentStep: step),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => step = (step + 1) % steps.length),
          child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
        ),
      ),
    ],
  );
}
