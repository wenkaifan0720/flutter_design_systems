import 'package:streamline_ui/streamline_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => StreamlineToaster(
    child: Center(
      child: Builder(
        builder: (context) => StreamlineButton(
          onPressed: () => showStreamlineToast(
            context,
            Text('Revision ${++revision} saved'),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
