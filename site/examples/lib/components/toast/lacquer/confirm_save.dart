import 'package:flutter/widgets.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => LacquerToaster(
    child: Center(
      child: Builder(
        builder: (context) => LacquerButton(
          onPressed: () =>
              showLacquerToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
