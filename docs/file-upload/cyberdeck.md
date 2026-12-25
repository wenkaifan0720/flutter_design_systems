# File upload in Cyberdeck

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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

- `title`: Primary prompt inside the zone.
- `subtitle`: Accepted formats or size limit hint.
- `buttonLabel`: Action button label.
- `files`: Currently selected file names.
- `onPick`: Callback to open a file picker; null disables the zone.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckFileUpload](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
