# File upload: `AntUploadZone`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`AntUploadZone(…)`

- `required String title`: The title, which says what to do.
- `String? hint`: A text below the title.
- `Widget icon = const AntIcon(AntIcons.inboxOutlined)`: The icon above the title.
- `required VoidCallback? onPressed`: Called when it is pressed, such as to open a file picker; null disables it.
- `bool isDropTarget = false`: Whether files are being dragged over it.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`AntUploadFile(…)`: A file of an `AntUploadList` or an `AntUploadPictures`.

- `required String name`: The name.
- `AntUploadStatus status = AntUploadStatus.done`: The status, which sets the mark.
- `double? progress`: How much of it is uploaded, from 0 to 1; null when that isn't known.
- `Widget? picture`: A small picture of it, for an `AntUploadPictures`.
- `VoidCallback? onPressed`: Called when it is pressed, such as to open it.
- `VoidCallback? onRemove`: Called when its delete button is pressed; null shows no button.

Used with it: [`AntUploadList`](forms.md).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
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
      child: switch (attachment) {
        null => AntUploadZone(
          title: 'Choose a file',
          hint: 'One file, up to 10 MB',
          onPressed: chooseFile,
        ),
        final file => AntUploadList(
          files: [
            AntUploadFile(
              name: file.name,
              onRemove: () => setState(() => attachment = null),
            ),
          ],
        ),
      },
    ),
  );
}
```
