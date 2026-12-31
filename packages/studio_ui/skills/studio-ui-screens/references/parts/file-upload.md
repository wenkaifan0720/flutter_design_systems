# File upload: `StudioFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`StudioFileDrop(…)`

- `required VoidCallback? onChoose`: Called by the button to choose files; null disables it.
- `List<StudioFile> files = const []`: The files, in order.
- `ValueChanged<StudioFile>? onRemove`: Called by a file's button to remove it; null has no such button.
- `String? labelText`: The label above it.
- `String? hintText`: The text in the area, as which files it takes.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? chooseLabel`: The label of the button to choose files; null uses `StudioLocalizations.fileDropChooseLabel`, "Choose a file".
- `String? removeLabel`: The name of the button to remove a file, for a screen reader, which reads the file's name after it; null says "Remove" in the user's language.
- `bool multiple = true`: Whether it takes several files.
- `bool dragging = false`: Whether a dragged file is over the area, whose edge is then lit.

## Its pieces

`StudioFile(…)`: A file in a `StudioFileDrop`.

- `required String name`: The name.
- `required int bytes`: The size in bytes.
- `double? progress`: How much of it is uploaded, from 0 to 1; null before and after the upload.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:studio_ui/studio_ui.dart';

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
      child: StudioFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            StudioFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
