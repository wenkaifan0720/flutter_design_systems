import 'package:neumorphism_ui/neumorphism_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => NeumorphicToaster(
    child: Center(
      child: Builder(
        builder: (context) => NeumorphicButton(
          child: Text('Save draft'),
          onPressed: () => showNeumorphicSnackBar(
            context,
            message: 'Revision ${++revision} saved',
          ),
        ),
      ),
    ),
  );
}
