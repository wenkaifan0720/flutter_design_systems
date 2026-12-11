import 'package:pixel_art_ui/pixel_art_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});

  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;

  @override
  Widget build(BuildContext context) {
    final names = ['Ana Lee', 'Jo Ray', if (invited) 'Kim Yu'];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final (i, name) in names.indexed)
                PixelAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  tone: i,
                  semanticLabel: name,
                ),
            ],
          ),
          const PixelGapY(6),
          Text(names.join(', ')),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
