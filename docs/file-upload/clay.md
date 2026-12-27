# File upload in Claymorphism

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:clay_ui/clay_ui.dart';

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
      child: ClayFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            ClayFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: The text above the tray.
- `onChoose`: Opens the platform's picker; null turns the tray off.
- `files`: The files chosen.
- `onRemove`: Takes a file out; null: files stay.

API: [ClayFileDrop](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayFileDrop-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
