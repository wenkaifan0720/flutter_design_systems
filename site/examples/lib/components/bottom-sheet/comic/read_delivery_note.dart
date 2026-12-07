import 'package:comic_ui/comic_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('Delivery note'),
    onPressed: () => showComicBottomSheet<void>(
      context,
      builder: (_) => const ComicBottomSheet(
        title: Text('Delivery note'),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
