# File upload in WeUI

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Attach a file

```dart
import 'package:we_design_ui/we_design_ui.dart';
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
      child: WeFileUpload(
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
  const WeApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onPressed`: Called when the button is pressed, to open a file picker; null disables it.
- `buttonLabel`: The label of the button.
- `files`: The names of the chosen files.
- `onRemoved`: Called with the index of a file whose delete button is pressed; null shows no such button.
- `labelText`: The label.
- `message`: A text below the label of the button.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `required`: Whether it must be filled in.
- `dragging`: Whether files are being dragged over it.

API: [WeFileUpload](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
