import 'package:carbon_ui/carbon_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton(
    onPressed: () => showCarbonBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
