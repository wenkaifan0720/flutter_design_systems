# File upload: `FrostedFileUpload`

A file input lets someone select a document from their device. Use a label that says what the attachment is for.

## How it is made

`FrostedFileUpload(…)`

- `String? labelText`: Identifies the attachment field.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `VoidCallback? onPressed`: Opens the browser’s file chooser.
- `List<FrostedUploadFile> files = const []`: Files already selected.
- `ValueChanged<FrostedUploadFile>? onRemoved`: Removes the chosen file from this example.
- `String? hintText`: What it takes ("PDF or images, up to 10 MB").
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `bool dragging = false`: Whether a dragged file is over it.
- `bool acceptsDrops = true`: Whether the app takes files dropped on it: the well then invites a drop beside Choose a file ("or drop it here").
- `String? errorText`: What is wrong, under it in the over text colour.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.

## Its pieces

`FrostedUploadFile(name, …)`

- `Widget name`: Its name.
- `int? bytes`: Its size.
- `double? progress`: How far it has gone up, 0 to 1; null when it is up.
- `Widget? error`: What went wrong with it.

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
