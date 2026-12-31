# File upload in Terminal

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:terminal_ui/terminal_ui.dart';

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
      child: TermFileField(
        labelText: 'Attachment',
        onBrowse: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: The label, in the top of the frame.
- `onBrowse`: Called when its button is pressed; null disables it.
- `files`: The names of the files.
- `onRemoved`: Called with the index of the file whose remove button is pressed; null shows none.

API: [TermFileField](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermFileField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
