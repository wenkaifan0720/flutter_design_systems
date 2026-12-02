import 'package:civic_ui/civic_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  String reviewer = 'Ana Lee';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      CivicAvatar(name: reviewer, size: 48),
      Text(reviewer),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(
          () => reviewer = reviewer == 'Ana Lee' ? 'Jo Ray' : 'Ana Lee',
        ),
        child: const Text('Switch reviewer'),
      ),
    ],
  );
}
