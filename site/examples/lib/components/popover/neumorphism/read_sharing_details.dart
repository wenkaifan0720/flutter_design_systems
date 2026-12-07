import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicPopover(
    semanticLabel: 'Sharing details',
    trigger: (_, toggle) =>
        NeumorphicButton(onPressed: toggle, child: Text('Sharing details')),
    content: const Text('Only invited people can read this file.'),
  );
}
