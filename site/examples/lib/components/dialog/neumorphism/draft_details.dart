import 'package:neumorphism_ui/neumorphism_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton.filled(
    child: Text('View draft details'),
    onPressed: () => showNeumorphicDialog(
      context,
      builder: (context) => NeumorphicDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          NeumorphicButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
