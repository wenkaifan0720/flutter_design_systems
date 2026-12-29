# File upload in Art Deco

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:lacquer_ui/lacquer_ui.dart';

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
      child: LacquerFileDrop(
        chooseLabel: const Text('Choose file'),
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onChoose`: Called when the plate is pressed: open the picker.
- `files`: The names of the files chosen.
- `onRemove`: Called with a file's place in `files` when its key is pressed; null: the files show no key.
- `labelText`: What it asks for, over it.
- `hintText`: What it takes (kinds, sizes), inside the field.
- `chooseLabel`: The button's label.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `icon`: The icon in the field.

API: [LacquerFileDrop](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerFileDrop-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
