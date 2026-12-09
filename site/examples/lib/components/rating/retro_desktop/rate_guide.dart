import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  int score = 3;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopRating(
          semanticLabel: 'Rate the guide',
          value: score.toDouble(),
          onChanged: (next) => setState(() => score = next),
        ),
        const SizedBox(height: 12),
        Text('Rated $score out of 5'),
      ],
    ),
  );
}
