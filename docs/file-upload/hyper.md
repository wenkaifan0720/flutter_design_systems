# File upload in HyperOS

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Attach a file

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:web/web.dart' as web;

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
      child: HyperFileUpload(
        labelText: 'Attachment',
        buttonLabel: 'Choose file',
        onPressed: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onPressed`: Called when the button is pressed, to open a file dialog; null disables it.
- `buttonLabel`: The label of the button.
- `files`: The names of the chosen files.
- `onRemoved`: Called with the number of the file whose remove button is pressed; null shows no such buttons.
- `labelText`: The label above it.
- `message`: The text before the button.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `style`: Its style, over `HyperThemeData.fileUploadStyle`: the background, the outline, the corners and the space inside.

API: [HyperFileUpload](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
