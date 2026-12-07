import 'package:civic_ui/civic_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  final reviewers = ['Ana Lee', 'Jo Ray'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      CivicAvatarGroup(names: reviewers),
      Text(reviewers.join(', ')),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(
          () => reviewers.contains('Kim Yu')
              ? reviewers.remove('Kim Yu')
              : reviewers.add('Kim Yu'),
        ),
        child: Text(reviewers.contains('Kim Yu') ? 'Remove Kim' : 'Invite Kim'),
      ),
    ],
  );
}
