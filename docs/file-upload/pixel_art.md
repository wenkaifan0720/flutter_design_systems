# File upload in Pixel

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Attach a file

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';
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
      child: PixelFileUpload(
        labelText: 'Attachment',
        buttonLabel: const Text('Choose file'),
        onPressed: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `labelText`: The words over it.
- `buttonLabel`: The box's words: what the app's chooser does.
- `onPressed`: Opens the app's file chooser; null turns the box off.
- `files`: The files chosen, by name, each in a well under the box.
- `onRemoved`: Called with the index of a file to take away; null shows no keys.
- `message`: What to attach, and how big, over the box.

API: [PixelFileUpload](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
