import 'package:pixel_art_ui/pixel_art_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => PixelToaster(
    child: Center(
      child: Builder(
        builder: (context) => PixelButton(
          onPressed: () =>
              showPixelToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
