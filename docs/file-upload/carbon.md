# File upload in IBM Carbon

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonFileUpload(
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
  const CarbonApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onPressed`: Called when pressed, to open a file chooser; null disables it.
- `buttonLabel`: What it says inside, such as "Choose a file".
- `files`: The names of the chosen files.
- `onRemoved`: Called with the index of the file to remove; null leaves the buttons out.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `message`: A text above it, such as which files are allowed.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `style`: Its style, over `CarbonThemeData.fileUploadStyle`.

API: [CarbonFileUpload](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
