import 'package:minimal_ui/minimal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('File details'),
    onPressed: () => showMinimalSheet<void>(
      context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
