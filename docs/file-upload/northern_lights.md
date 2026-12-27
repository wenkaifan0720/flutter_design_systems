# File upload in Northern Lights

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Attach a file

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';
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
      child: AuroraFileUpload(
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
  const AuroraApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onPressed`: Opens your file picker. Null disables the box.
- `buttonLabel`: The text of the button.
- `files`: The names of the added files.
- `onRemoved`: Called with the index of the file to remove. Null hides the remove buttons.
- `labelText`: The label above the box.
- `message`: Which files are accepted, such as "PDF or PNG, up to 10 MB".
- `helperText`: Help under the box.
- `errorText`: An error message under the box.

API: [AuroraFileUpload](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
