# File upload: `ComicFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`ComicFileUpload(…)`

- `required String labelText`: The label above it.
- `String? hintText`: A quieter text in it, such as "PNG or JPG, up to 10 MB".
- `List<ComicDroppedFile> files = const []`: The chosen files.
- `VoidCallback? onChoose`: Called when the button is pressed, to open your file picker; null disables it.
- `ValueChanged<Object>? onDrop`: Called with the data of a `Draggable` that is dropped on it; null takes none.
- `ValueChanged<int>? onRemove`: Called with the index of a file when its remove button is pressed; null leaves the buttons out.
- `String? errorText`: The error text; null when there is no error.
- `bool dragging = false`: Whether files from outside the app are over it.

## Its pieces

`ComicDroppedFile(name, …)`: A file in a `ComicFileUpload`.

- `String name`: The name.
- `String? size`: The size as a text, such as "2.4 MB".
- `double? progress`: How much of it is uploaded, from 0 to 1; null shows no bar.
- `String? error`: The error text; null when there is no error.

Has to be true: `progress == null || (progress >= 0 && progress <= 1)`.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicFileUpload(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [if (attachment case final file?) ComicDroppedFile(file.name)],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
