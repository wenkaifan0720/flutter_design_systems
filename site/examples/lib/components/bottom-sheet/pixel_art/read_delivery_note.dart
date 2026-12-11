import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => PixelButton(
    onPressed: () => showPixelBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const PixelText('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
