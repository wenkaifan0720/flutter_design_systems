import 'package:civic_ui/civic_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});
  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool wide = true;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        CivicSegmentedControl<bool>(
          labelText: 'Frame',
          segments: const [
            CivicSegment(value: true, label: 'Wide cover'),
            CivicSegment(value: false, label: 'Square cover'),
          ],
          value: wide,
          onChanged: (next) => setState(() => wide = next),
        ),
        SizedBox(
          width: 200,
          child: CivicImage(
            image: null,
            description: 'Route guide cover',
            caption: Text('Route guide'),
            aspectRatio: wide ? 16 / 9 : 1,
          ),
        ),
      ],
    ),
  );
}
