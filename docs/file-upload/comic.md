# File upload in Comic

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicFileUpload(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [if (attachment case final file?) ComicDroppedFile(file.name)],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `onChoose`: Called when the button is pressed, to open your file picker; null disables it.
- `files`: The chosen files.
- `onRemove`: Called with the index of a file when its remove button is pressed; null leaves the buttons out.

API: [ComicFileUpload](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
