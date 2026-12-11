import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});

  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  int step = 0;
  static const steps = ['Cart', 'Address', 'Review'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PixelStepProgress(steps: steps, currentStep: step),
          const PixelGapY(6),
          Text('Step ${step + 1}: ${steps[step]}'),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
