import 'package:civic_ui/civic_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CivicPopover(
    title: Text('Sharing details'),
    content: const Text('Only invited people can read this file.'),
    builder: (context, anchor) => CivicButton.secondary(
      expand: false,
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
  );
}
