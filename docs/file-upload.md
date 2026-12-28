# File upload

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/file-upload/cupertino.md).

## Attach a file

Files that are dropped come from a package of your choice; the zone shows the state you give it.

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

- `title`: What to do.
- `hint`: More about it, in grey.
- `icon`: A sign over the words.
- `onPressed`: Opens the files; null turns it off.
- `isDropTarget`: Whether files are held over it.

API: [AntUploadZone](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadZone-class.html)

## Parameters of AntUploadList

- `files`: The files.

API: [AntUploadList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadList-class.html)

## Parameters of AntUploadPictures

- `files`: The pictures.
- `onAdd`: Opens the files for one more; there is no plus when null.
- `addLabel`: What the plus says: under it on a computer, to a screen reader on a phone.
- `maxCount`: How many there can be: the plus goes with the last.

API: [AntUploadPictures](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadPictures-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
