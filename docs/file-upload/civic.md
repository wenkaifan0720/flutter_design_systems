# File upload in Civic

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:civic_ui/civic_ui.dart';

class AttachFile extends StatefulWidget {
  const AttachFile({super.key});
  @override
  State<AttachFile> createState() => _AttachFileState();
}

class _AttachFileState extends State<AttachFile> {
  web.File? attachment;
  void chooseFile() {
    final input = web.HTMLInputElement()..type = 'file';
    input.onChange.first.then((_) {
      final file = input.files?.item(0);
      if (mounted && file != null) setState(() => attachment = file);
    });
    input.click();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: CivicFileUpload(
        labelText: 'Attachment',
        onChoose: chooseFile,
        chooseLabel: 'Choose a file',
        emptyLabel: 'No file selected',
        fileName: attachment?.name,
        removeLabel: 'Remove',
        onRemoved: () => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: Identifies the attachment field.
- `onChoose`: Opens the browser’s file chooser.
- `fileName`: Selected filename shown beside the chooser.
- `onRemoved`: Clears the file selection.

API: [CivicFileUpload](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
