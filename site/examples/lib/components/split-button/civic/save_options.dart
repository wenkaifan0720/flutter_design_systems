import 'package:civic_ui/civic_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});
  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String status = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicSplitButton(
        label: Text('Save'),
        menuLabel: 'Save options',
        expand: false,
        onPressed: () => setState(() => status = 'Draft saved'),
        actions: [
          CivicSplitAction(
            'Save a copy',
            onPressed: () => setState(() => status = 'Copy saved'),
          ),
        ],
      ),
      Text(status),
    ],
  );
}
