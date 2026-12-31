# File upload: `MinimalFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`MinimalFileUpload(…)`

- `required String title`: The title, which says what to drop or choose.
- `String? link`: The text in `title` that looks like a link, such as "browse".
- `String? hint`: A second line, such as the kinds of files and the largest size.
- `VoidCallback? onBrowse`: Called when pressed, to open a file picker; null disables it.
- `bool dragOver = false`: Whether files are being dragged over it, which your app has to find out.
- `List<MinimalUploadFile> files = const []`: The files listed below it.
- `ValueChanged<MinimalUploadFile>? onRemove`: Called with a file when its remove button is pressed; null leaves the buttons out.
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the files are wrong: the border is red, without an error text.

## Its pieces

`MinimalUploadFile(…)`: A file in the list of a `MinimalFileUpload`.

- `required String name`: Its name.
- `int? bytes`: Its size in bytes; null doesn't show it.
- `double? progress`: How much is uploaded, from 0 to 1; null shows no progress.
- `Widget? error`: What went wrong, shown in red in place of the progress.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalFileUpload(
        title: 'Choose an attachment',
        onBrowse: chooseFile,
        link: 'Browse files',
        files: [
          if (attachment case final file?)
            MinimalUploadFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
