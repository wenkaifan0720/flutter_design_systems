import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => MacOs9Toaster(
    child: Center(
      child: Builder(
        builder: (context) => MacOs9Button(
          onPressed: () =>
              showMacOs9Toast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
