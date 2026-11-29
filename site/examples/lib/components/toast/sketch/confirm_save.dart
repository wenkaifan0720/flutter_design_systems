import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => SketchToaster(
    child: Center(
      child: Builder(
        builder: (context) => SketchButton(
          onPressed: () =>
              showSketchToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
