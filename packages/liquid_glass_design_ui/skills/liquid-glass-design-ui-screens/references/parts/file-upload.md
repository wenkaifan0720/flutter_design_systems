# File upload: `GlassFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`GlassFileDrop(…)`

- `required VoidCallback? onChoose`: Opens the app's file chooser; null when it can't be used.
- `bool dragging = false`: Whether a file is being dragged over it.
- `Widget? label`: The text; "Drop files here" in the app's language when null.
- `Widget? buttonLabel`: What its button says; "Choose", in the app's language, when null.
- `String? semanticLabel`: What a screen reader calls it; the `label` and the `buttonLabel` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassUploadRow(…)`: A file on its way, as a row under a `GlassFileDrop`: its name, how much has gone, a thin bar and a cross to stop it; a tick once it is there.

- `required Widget name`: The file's name, in the page's ink.
- `required double progress`: How much of it has gone, from 0 to 1; at 1 it is there.
- `Widget? detail`: How much has gone in words, smaller and grey ("1.2 of 2.4 MB"), or its size once it is there.
- `VoidCallback? onCancel`: Stops it; no cross when null.
- `String? cancelLabel`: What a screen reader calls the cross, such as "Cancel upload" where a list holds several; Cancel in the app's language when null.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `progress >= 0 && progress <= 1`.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          GlassFileDrop(
            label: const Text('Attachment'),
            buttonLabel: const Text('Choose file'),
            onChoose: chooseFile,
          ),
          if (attachment case final file?)
            GlassUploadRow(
              name: Text(file.name),
              progress: 1,
              detail: Text('${(file.size / 1024).ceil()} KB'),
              onCancel: () => setState(() => attachment = null),
            ),
        ],
      ),
    ),
  );
}
```
