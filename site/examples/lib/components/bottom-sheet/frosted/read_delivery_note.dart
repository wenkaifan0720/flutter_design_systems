import 'package:frosted_ui/frosted_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => showFrostedBottomSheet<void>(
      context,
      builder: (sheetContext) => FrostedBottomSheet(
        title: Text('Delivery note'),
        onClose: () => Navigator.pop(sheetContext),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
    child: Text('Delivery note'),
  );
}
