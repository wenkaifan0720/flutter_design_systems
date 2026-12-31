# File upload in Ant Design

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Attach a file

To take files that people drop, use a package of your choice; the area shows the state you give it.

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

void main() => runApp(
  const AntApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `title`: The title, which says what to do.
- `hint`: A text below the title.
- `icon`: The icon above the title.
- `onPressed`: Called when it is pressed, such as to open a file picker; null disables it.
- `isDropTarget`: Whether files are being dragged over it.

API: [AntUploadZone](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadZone-class.html)

## Parameters of AntUploadList

- `files`: The files.

API: [AntUploadList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadList-class.html)

## Parameters of AntUploadPictures

- `files`: The pictures.
- `onAdd`: Called when the button to add a picture is pressed; null shows no button.
- `addLabel`: The label of the button to add a picture.
- `maxCount`: The largest number of pictures.

API: [AntUploadPictures](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadPictures-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
