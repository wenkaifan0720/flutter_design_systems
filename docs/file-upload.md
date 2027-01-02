# File upload

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/cupertino.md).

## Attach a file

To take files that people drop, use a package of your choice; the area shows the state you give it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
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
      child: switch (attachment) {
        null => AntUploadZone(
          title: 'Choose a file',
          hint: 'One file, up to 10 MB',
          onPressed: chooseFile,
        ),
        final file => AntUploadList(
          files: [
            AntUploadFile(
              name: file.name,
              onRemove: () => setState(() => attachment = null),
            ),
          ],
        ),
      },
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `title`: The title, which says what to do.
- `hint`: A text below the title.
- `icon`: The icon above the title.
- `onPressed`: Called when it is pressed, such as to open a file picker; null disables it.
- `isDropTarget`: Whether files are being dragged over it.

API: [AntUploadZone](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadZone-class.html)

## Parameters of AntUploadList

- `files`: The files.

API: [AntUploadList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadList-class.html)

## Parameters of AntUploadPictures

- `files`: The pictures.
- `onAdd`: Called when the button to add a picture is pressed; null shows no button.
- `addLabel`: The label of the button to add a picture.
- `maxCount`: The largest number of pictures.

API: [AntUploadPictures](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadPictures-class.html)

## Shared behaviour

- **Keyboard and focus.** The button is a Tab stop. Enter or Space opens the device’s own window for choosing files. Dropping files is an extra, never the only way.
- **Screen readers.** Say in words which files you take and how large they may be. A chosen file is read with its name.
- **Direction and type.** A file’s name keeps its own order in right-to-left text.
