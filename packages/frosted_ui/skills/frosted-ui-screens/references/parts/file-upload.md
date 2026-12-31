# File upload: `FrostedFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`FrostedFileUpload(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `VoidCallback? onPressed`: Called by the button to choose a file; null disables it.
- `List<FrostedUploadFile> files = const []`: The files so far.
- `ValueChanged<FrostedUploadFile>? onRemoved`: Called with a file to remove; null leaves the remove buttons out.
- `String? hintText`: What it takes, as "PDF or images, up to 10 MB".
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `bool dragging = false`: Whether a file is being dragged over it.
- `bool acceptsDrops = true`: Whether files can be dropped on it.
- `String? errorText`: The error message below it; null for none.
- `Widget? error`: The error message as a widget, instead of `errorText`.

Has to be true: `labelText != null || label != null`.

## Its pieces

`FrostedUploadFile(name, …)`: A file of a `FrostedFileUpload`.

- `Widget name`: Its name.
- `int? bytes`: Its size.
- `double? progress`: How much of it is uploaded, from 0 to 1; null when it is done.
- `Widget? error`: The error message.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedFileUpload(
        labelText: 'Attachment',
        onPressed: chooseFile,
        files: [
          if (attachment case final file?) FrostedUploadFile(Text(file.name)),
        ],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
