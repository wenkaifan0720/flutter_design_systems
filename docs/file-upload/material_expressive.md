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

- `labelText`: The label.
- `onBrowse`: Called when the button is pressed, to open a file picker; null disables it.
- `files`: The chosen files.
- `onRemove`: Called with the index of a file when its button to remove it is pressed; null shows no such buttons.

API: [ExpressiveFileUpload](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
