import 'package:brutal_ui/brutal_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrutalSplitButton(
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          BrutalMenuItem(
            label: Text('Save a copy'),
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
        child: const Text('Save'),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
