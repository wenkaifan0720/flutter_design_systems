import 'package:terminal_ui/terminal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => TermPopover(
    title: Text('Sharing details'),
    anchorBuilder: (_, anchor) =>
        TermButton(label: Text('Sharing details'), onPressed: anchor.toggle),
    builder: (_) => const Text('Only invited people can read this file.'),
  );
}
