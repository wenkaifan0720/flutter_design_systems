import 'package:civic_ui/civic_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicTooltip(
        message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => saved = !saved),
          child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
        ),
      ),
      Text(saved ? 'In Saved files' : 'Not saved'),
    ],
  );
}
