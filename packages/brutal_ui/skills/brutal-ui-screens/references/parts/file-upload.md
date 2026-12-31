# File upload: `BrutalFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`BrutalFileDrop(…)`

- `required VoidCallback? onChoose`: Called on a tap, to choose files; null disables the box.
- `String? buttonLabel`: The label in the box; null uses `BrutalLocalizations.chooseFileLabel`.
- `List<BrutalFile> files = const []`: The files.
- `ValueChanged<BrutalFile>? onRemove`: Called with a file that the user removes; null shows no button.
- `String? labelText`: The label above the box.
- `String? hintText`: Which files can be added, below the label in the box.
- `String? errorText`: The error text below the box, with a red border.
- `bool dragging = false`: Whether a file is being dragged over the box.

## Its pieces

`BrutalFile(…)`: A file of a `BrutalFileDrop`.

- `required String name`: The name.
- `required int bytes`: The size.
- `double? progress`: How much of the file is uploaded, 0 to 1; null when it is done.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:brutal_ui/brutal_ui.dart';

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
      child: BrutalFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            BrutalFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
