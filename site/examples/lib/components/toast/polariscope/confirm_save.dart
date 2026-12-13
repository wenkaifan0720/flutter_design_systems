import 'package:polariscope_ui/polariscope_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => PolariscopeToaster(
    child: Center(
      child: Builder(
        builder: (context) => PolariscopeButton(
          onPressed: () => showPolariscopeToast(
            context,
            Text('Revision ${++revision} saved'),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
