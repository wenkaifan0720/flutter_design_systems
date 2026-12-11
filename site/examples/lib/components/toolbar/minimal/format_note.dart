import 'package:minimal_ui/minimal_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      MinimalToolbar(
        semanticLabel: 'Text formatting',
        children: [
          MinimalIconButton(
            const Text('B', style: TextStyle(fontWeight: FontWeight.w700)),
            semanticLabel: 'Bold',
            selected: bold,
            variant: MinimalIconButtonVariant.ghost,
            onPressed: () => setState(() => bold = !bold),
          ),
          MinimalIconButton(
            const Text('I', style: TextStyle(fontStyle: FontStyle.italic)),
            semanticLabel: 'Italic',
            selected: italic,
            variant: MinimalIconButtonVariant.ghost,
            onPressed: () => setState(() => italic = !italic),
          ),
          MinimalIconButton(
            const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            variant: MinimalIconButtonVariant.ghost,
            onPressed: () => setState(() => underline = !underline),
          ),
          MinimalButton(
            variant: MinimalButtonVariant.ghost,
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}
