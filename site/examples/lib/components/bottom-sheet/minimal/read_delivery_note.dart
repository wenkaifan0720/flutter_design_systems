import 'package:minimal_ui/minimal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('Delivery note'),
    onPressed: () => showMinimalBottomSheet<void>(
      context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
