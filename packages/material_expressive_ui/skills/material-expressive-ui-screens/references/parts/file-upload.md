# File upload: `ExpressiveFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`ExpressiveFileUpload(…)`

- `required String labelText`: The label.
- `required VoidCallback? onBrowse`: Called when the button is pressed, to open a file picker; null disables it.
- `String? helperText`: The help text under it, such as the kinds of files; null for none.
- `Widget? browseLabel`: The label of the button; "Choose files" in the app's language when null.
- `bool dragging = false`: Whether a dragged file is over it.
- `String? errorText`: The error text under it; null when there is no error.
- `List<ExpressiveChosenFile> files = const <ExpressiveChosenFile>[]`: The chosen files.
- `ValueChanged<int>? onRemove`: Called with the index of a file when its button to remove it is pressed; null shows no such buttons.
- `String? semanticLabel`: The name for a screen reader; "File input" in the app's language when null.
- `FocusNode? focusNode`: The focus node of the button; null creates one.
- `bool autofocus = false`: Whether the button takes the focus when it first appears.

## Its pieces

`ExpressiveChosenFile(name, …)`: A file that was chosen.

- `String name`: The name of the file.
- `Widget? detail`: A second line, such as its size; null for none.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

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
```
