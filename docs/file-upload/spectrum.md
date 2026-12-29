# File upload in Adobe Spectrum

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Attach a file

Files that are dropped come from a package of your choice; the zone shows the state you give it.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';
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
      child: SpectrumDropZone(
        child: switch (attachment) {
          null => SpectrumIllustratedMessage(
            illustration: const SpectrumIllustration(
              SpectrumIllustrations.cloudUpload,
            ),
            title: const Text('Add an attachment'),
            message: const Text('One file, up to 10 MB'),
            actions: [
              SpectrumButton(
                onPressed: chooseFile,
                child: const Text('Choose file'),
              ),
            ],
          ),
          final file => SpectrumIllustratedMessage(
            illustration: const SpectrumIllustration(
              SpectrumIllustrations.fileText,
            ),
            title: Text(file.name),
            actions: [
              SpectrumButton(
                variant: SpectrumButtonVariant.secondary,
                onPressed: () => setState(() => attachment = null),
                child: const Text('Remove'),
              ),
            ],
          ),
        },
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `child`: What stands in the zone, usually a `SpectrumIllustratedMessage` with a button.
- `isDropTarget`: Whether files are held over it now. The zone turns blue.
- `replaceMessage`: Words over a full zone while files are held over it, such as "Drop to replace".
- `semanticLabel`: The name of the zone, for a screen reader.

API: [SpectrumDropZone](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumDropZone-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
