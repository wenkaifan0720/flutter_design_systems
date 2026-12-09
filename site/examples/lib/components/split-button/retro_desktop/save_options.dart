import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopSplitButton(
          label: Text('Save'),
          onPressed: () => setState(() => result = 'Draft saved'),
          menuLabel: 'Save options',
          actions: [
            RawSplitAction(
              label: 'Save a copy',
              onPressed: () => setState(() => result = 'Copy saved'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(result),
      ],
    ),
  );
}
