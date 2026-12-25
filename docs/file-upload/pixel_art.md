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

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
