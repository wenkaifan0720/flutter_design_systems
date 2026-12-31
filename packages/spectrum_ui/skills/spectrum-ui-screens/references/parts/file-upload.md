# File upload: `SpectrumDropZone`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`SpectrumDropZone(…)`

- `required Widget child`: The content, usually a `SpectrumIllustratedMessage`.
- `bool isDropTarget = false`: Whether files are over it.
- `String? replaceMessage`: A text over `child` while files are over it, such as that they replace the old ones.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`SpectrumButton`](button.md), [`SpectrumButtonVariant`](button.md), [`SpectrumIllustratedMessage`](empty-state.md), [`SpectrumIllustration`](page.md).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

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
```
