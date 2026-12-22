import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});

  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  // The toast comes out of the button that saved, and an Undo puts it back into it.
  @override
  Widget build(BuildContext context) => Center(
    child: GlassToastAnchor(
      tag: 'save',
      child: Builder(
        builder: (context) => GlassButton(
          onPressed: () => GlassToaster.show(
            context,
            RawToast(
              message: 'Revision ${++revision} saved',
              actionLabel: 'Undo',
              onAction: () => setState(() => revision--),
            ),
            from: 'save',
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
