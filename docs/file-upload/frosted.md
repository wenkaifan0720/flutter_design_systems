# File upload in Frosted Glass

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedFileUpload(
        labelText: 'Attachment',
        onPressed: chooseFile,
        files: [
          if (attachment case final file?) FrostedUploadFile(Text(file.name)),
        ],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: The label above the field.
- `onPressed`: Called by the button to choose a file; null disables it.
- `files`: The files so far.
- `onRemoved`: Called with a file to remove; null leaves the remove buttons out.

API: [FrostedFileUpload](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
