# File upload in Liquid Glass

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Attach a file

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

void main() => runApp(
  const GlassApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onChoose`: Opens the app's file chooser; null when it can't be used.
- `dragging`: Whether a file is being dragged over it.
- `label`: The text; "Drop files here" in the app's language when null.
- `buttonLabel`: What its button says; "Choose", in the app's language, when null.
- `semanticLabel`: What a screen reader calls it; the `label` and the `buttonLabel` when null.
- `GlassUploadRow`: A file on its way, as a row under a `GlassFileDrop`: its name, how much has gone, a thin bar and a cross to stop it; a tick once it is there.

API: [GlassFileDrop](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassFileDrop-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
