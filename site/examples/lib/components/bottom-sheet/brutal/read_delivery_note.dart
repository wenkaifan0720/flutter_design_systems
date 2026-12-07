import 'package:brutal_ui/brutal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton(
    child: Text('Delivery note'),
    onPressed: () => showBrutalSheet<void>(
      context: context,
      builder: (_) => const BrutalSheet(
        title: Text('Delivery note'),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
