# File upload in Sketch

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:sketch_ui/sketch_ui.dart';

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SketchFileUpload(
            buttonLabel: const Text('Choose file'),
            labelText: 'Attachment',
            onPressed: chooseFile,
            files: [if (attachment case final file?) file.name],
            onRemoved: (_) => setState(() => attachment = null),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onPressed`: Called when the button is pressed, to open a file picker; null disables it.
- `files`: The names of the chosen files.
- `onRemoved`: Called with the index of the file to remove; null shows no buttons to remove files.
- `labelText`: The label above it.
- `message`: A text above the button, such as which files it takes.
- `buttonLabel`: The label of the button.
- `helperText`: The help text under it.
- `errorText`: The error text under it.

API: [SketchFileUpload](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
