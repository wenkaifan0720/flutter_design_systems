# File upload: `Win95DropZone`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`Win95DropZone(…)`

- `required Widget child`: What stands in it.
- `bool isDropTarget = false`: Whether files are held over it now.
- `String? semanticLabel`: What it is for, for screen readers.

Used with it: [`Win95Button`](button.md).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:web/web.dart' as web;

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
      child: Win95DropZone(
        semanticLabel: 'Attachment',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(attachment?.name ?? 'One file, up to 10 MB'),
            if (attachment == null)
              Win95Button(
                onPressed: chooseFile,
                child: const Text('Choose file…'),
              )
            else
              Win95Button(
                onPressed: () => setState(() => attachment = null),
                child: const Text('Remove'),
              ),
          ],
        ),
      ),
    ),
  );
}
```
