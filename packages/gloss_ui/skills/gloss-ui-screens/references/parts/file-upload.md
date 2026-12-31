# File upload: `GlossFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`GlossFileDrop(…)`

- `String? errorText`: The error text under it.
- `required VoidCallback? onChoose`: Opens your app's file picker; null disables it.
- `List<GlossFile> files = const []`: The files chosen.
- `ValueChanged<GlossFile>? onRemove`: Removes a file; null leaves out the button.
- `String? labelText`: The label above it.
- `String? hintText`: What the tray says.
- `String? chooseLabel`: The button's label, such as "Add photos"; `GlossLocalizations.chooseFilesLabel` when null.
- `bool dragging = false`: Whether a dragged file is over it.

## Its pieces

`GlossFile(…)`: A file in a `GlossFileDrop`.

- `required String name`: Its name.
- `required int bytes`: Its size.
- `double? progress`: How much of it is uploaded, 0 to 1; null when it isn't uploading.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:gloss_ui/gloss_ui.dart';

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
      child: GlossFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            GlossFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
