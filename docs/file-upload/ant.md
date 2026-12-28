# File upload in Ant Design

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Attach a file

Files that are dropped come from a package of your choice; the zone shows the state you give it.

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

- `title`: What to do.
- `hint`: More about it, in grey.
- `icon`: A sign over the words.
- `onPressed`: Opens the files; null turns it off.
- `isDropTarget`: Whether files are held over it.

API: [AntUploadZone](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadZone-class.html)

## Parameters of AntUploadList

- `files`: The files.

API: [AntUploadList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadList-class.html)

## Parameters of AntUploadPictures

- `files`: The pictures.
- `onAdd`: Opens the files for one more; there is no plus when null.
- `addLabel`: What the plus says: under it on a computer, to a screen reader on a phone.
- `maxCount`: How many there can be: the plus goes with the last.

API: [AntUploadPictures](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadPictures-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
