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
