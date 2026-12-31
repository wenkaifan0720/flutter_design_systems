# File upload in Cyberpunk

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckFileUpload(
            title: Text('Attachment'),
            buttonLabel: Text('Choose file'),
            files: [if (attachment case final file?) Text(file.name)],
            onPick: chooseFile,
          ),
          const SizedBox(height: 12),
          Text(attachment?.name ?? 'No file selected'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `title`: What to choose.
- `subtitle`: More text below the title, such as which files are allowed.
- `buttonLabel`: The label of its button.
- `files`: The chosen files, one below the other.
- `onPick`: Called to open a file picker; null disables it.
- `style`: Its style, over `CyberdeckThemeData.fileUploadStyle` and `CyberdeckThemeData.cardStyle`.

API: [CyberdeckFileUpload](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
