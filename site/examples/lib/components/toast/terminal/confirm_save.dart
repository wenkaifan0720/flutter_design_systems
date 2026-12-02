import 'package:terminal_ui/terminal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => TermToaster(
    child: Center(
      child: Builder(
        builder: (context) => TermButton(
          label: Text('Save draft'),
          onPressed: () => showTermToast(
            context,
            message: 'Revision ${++revision} saved',
            tone: TermTone.success,
          ),
        ),
      ),
    ),
  );
}
