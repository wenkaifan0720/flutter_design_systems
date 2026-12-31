# File upload in Neumorphism

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicFileUpload(
        title: Text('Attachment'),
        onPressed: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `title`: The title; null says "Drop files here" in the user's language, or nothing without `acceptsDrops`.
- `onPressed`: Called when the button is pressed, to open a file picker; null disables it.
- `files`: The names of the chosen files.
- `onRemove`: Called with the index in `files` of the one to remove; null shows no buttons for it.

API: [NeumorphicFileUpload](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
