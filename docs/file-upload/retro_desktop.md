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

- `semanticLabel`: Identifies the attachment field.
- `onChoose`: Opens the browser’s file chooser.
- `files`: Files already selected.
- `onRemove`: Removes the chosen file from this example.

API: [RetroDesktopFileUpload](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
