import 'package:civic_ui/civic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (context) =>
          const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
