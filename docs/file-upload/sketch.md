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

- `onPressed`: Opens the app's file chooser; null turns the box off.
- `files`: The files chosen, by name.
- `onRemoved`: Called with the index of a file to take away; null shows no keys.
- `labelText`: The label above it.
- `message`: The text in the box; "Attach a file to this entry" when null.
- `buttonLabel`: The button's label; "Choose a file" when null.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.

API: [SketchFileUpload](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
