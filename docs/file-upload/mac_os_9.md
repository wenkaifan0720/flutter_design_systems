# File upload in Mac OS 9

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Attach a file

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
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
      child: MacOs9DropZone(
        semanticLabel: 'Attachment',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(attachment?.name ?? 'One file, up to 10 MB'),
            if (attachment == null)
              MacOs9Button(
                onPressed: chooseFile,
                child: const Text('Choose file…'),
              )
            else
              MacOs9Button(
                onPressed: () => setState(() => attachment = null),
                child: const Text('Remove'),
              ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `child`: What stands in it.
- `isDropTarget`: Whether files are held over it now.
- `semanticLabel`: What it is for, for screen readers.

API: [MacOs9DropZone](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9DropZone-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
