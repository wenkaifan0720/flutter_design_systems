# File upload in Hologram

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Attach a file

The frame is one key: Enter or Space opens the picker. The app opens the platform's own picker.

```dart
import 'package:hologram_ui/hologram_ui.dart';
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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramFileUpload(
          labelText: 'Attachment',
          buttonLabel: const Text('Choose file'),
          files: [?attachment?.name],
          onRemoved: (_) => setState(() => attachment = null),
          onPressed: chooseFile,
        ),
        const SizedBox(height: 12),
        Text(attachment?.name ?? 'No file selected'),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onPressed`: Opens the picker; null turns it off.
- `buttonLabel`: The frame's words.
- `files`: The files added, by name.
- `onRemoved`: Called with the index of a file taken away; null shows no remove keys.
- `labelText`: Its label, over it.
- `message`: What it takes, over the frame.
- `style`: Overrides, over `HologramThemeData.fileUploadStyle`.

API: [HologramFileUpload](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
