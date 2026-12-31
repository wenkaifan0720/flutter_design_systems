# File upload in Retro Desktop

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopFileUpload(
          semanticLabel: 'Attachment',
          onChoose: chooseFile,
          files: [if (attachment case final file?) file.name],
          onRemove: (_) => setState(() => attachment = null),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader, such as what the files are for.
- `onChoose`: Called when the button is pressed; null shows no button.
- `files`: The names of the chosen files.
- `onRemove`: Called with the place in `files` of the one to remove; null shows no buttons for it.

API: [RetroDesktopFileUpload](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
