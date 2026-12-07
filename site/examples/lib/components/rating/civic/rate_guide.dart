import 'package:civic_ui/civic_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  double score = 0;

  @override
  Widget build(BuildContext context) => CivicRating(
    labelText: 'Rate the guide',
    value: score,
    labels: const ['Very poor', 'Poor', 'Fair', 'Good', 'Very good'],
    onChanged: (next) => setState(() => score = next),
  );
}
