# File upload in IBM Carbon

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Attach a file

```dart
import 'package:web/web.dart' as web;
import 'package:carbon_ui/carbon_ui.dart';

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
        children: [
          CarbonFileUpload(
            buttonLabel: const Text('Choose file'),
            labelText: 'Attachment',
            onPressed: chooseFile,
            files: [if (attachment case final file?) file.name],
            onRemoved: (_) => setState(() => attachment = null),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: AttachFile()),
  ),
);
```

## Parameters

- `onPressed`: Opens the app's file chooser; null turns the box off.
- `buttonLabel`: The box's label (`Choose a file`, `Drag and drop files here or click to upload`): what the app's chooser does, the app's own, as a button's are.
- `files`: The files chosen, by name.
- `onRemoved`: Called with the index of a file to take away; null shows no keys.
- `labelText`: The label above it.
- `label`: What the field is, drawn over it in place of `labelText`.
- `message`: Carbon's description over the box (what to attach, how big); null for none.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `style`: Overrides, over `CarbonThemeData.fileUploadStyle`, for the box: its fill (`RawStyle.backgroundColor`), its dashed line (`RawStyle.side`, else `RawStyle.sideColor`; the error colour stays when it is wrong, and the faint line when off, unless the style gives that state a colour), its padding (`RawStyle.padding`) and size, its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and its pointer (`RawStyle.mouseCursor`).

API: [CarbonFileUpload](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonFileUpload-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the choose action and activate it. The system file chooser handles keyboard navigation until you pick a file or cancel.
- **Screen readers.** Read the attachment label before opening the chooser, then locate the selected file name in the example.
- **Direction and type.** Try a long file name at phone width and 200% text. Its letters keep their own order when the surrounding layout switches to RTL.
