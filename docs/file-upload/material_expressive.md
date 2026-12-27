# File upload in Material 3 Expressive

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      child: ExpressiveFileUpload(
        labelText: 'Attachment',
        onBrowse: chooseFile,
        files: [
          if (attachment case final file?) ExpressiveChosenFile(file.name),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: Identifies the attachment field.
- `onBrowse`: Opens the browser’s file chooser.
- `files`: Files already selected.
- `onRemove`: Removes the chosen file from this example.

API: [ExpressiveFileUpload](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
