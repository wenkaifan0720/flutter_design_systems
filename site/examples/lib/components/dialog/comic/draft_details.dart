import 'package:comic_ui/comic_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ComicButton.filled(
    child: Text('View draft details'),
    onPressed: () => showComicDialog<void>(
      context,
      builder: (dialogContext) => ComicDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          ComicButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
