import 'package:gloss_ui/gloss_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => GlossButton(
    child: Text('Delivery note'),
    onPressed: () => showGlossSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
