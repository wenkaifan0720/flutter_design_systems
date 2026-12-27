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

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
