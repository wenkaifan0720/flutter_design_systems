# File upload in Civic

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:civic_ui/civic_ui.dart';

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
      child: CivicFileUpload(
        labelText: 'Attachment',
        onChoose: chooseFile,
        chooseLabel: 'Choose a file',
        emptyLabel: 'No file selected',
        fileName: attachment?.name,
        removeLabel: 'Remove',
        onRemoved: () => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: The label.
- `onChoose`: Called to choose a file; null disables it.
- `fileName`: The name of the chosen file; null for none.
- `onRemoved`: Called to remove the file; null shows no link.

API: [CivicFileUpload](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
