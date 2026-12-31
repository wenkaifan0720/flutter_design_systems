# File upload: `ClayFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`ClayFileDrop(…)`

- `required VoidCallback? onChoose`: Opens your app's file picker; null disables it.
- `List<ClayFile> files = const []`: The files chosen.
- `ValueChanged<ClayFile>? onRemove`: Removes a file; null leaves out the button.
- `String? labelText`: The label above it.
- `String? hintText`: The text in the area, such as which files it takes.
- `String? chooseLabel`: The label of the button; null uses `ClayLocalizations.chooseFilesLabel`.
- `String? errorText`: The error text under it.
- `bool dragging = false`: Whether a file is being dragged over it.

## Its pieces

`ClayFile(…)`: A file of a `ClayFileDrop`.

- `required String name`: Its name.
- `required int bytes`: Its size in bytes.
- `double? progress`: How much of it is uploaded, 0 to 1; null when it isn't uploading.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:clay_ui/clay_ui.dart';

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
      child: ClayFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            ClayFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
