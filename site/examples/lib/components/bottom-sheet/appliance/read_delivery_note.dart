import 'package:appliance_ui/appliance_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ApplianceButton(
    child: Text('Delivery note'),
    onPressed: () => showApplianceBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
