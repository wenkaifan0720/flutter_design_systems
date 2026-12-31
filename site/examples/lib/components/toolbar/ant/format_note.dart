import 'package:ant_design_ui/ant_design_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  // A screen reader says "selected" for a letter that is on.
  Widget _letter(
    AntIconData icon,
    String name, {
    required bool on,
    required VoidCallback onPressed,
  }) => MergeSemantics(
    child: Semantics(
      selected: on,
      child: AntButton.icon(
        type: on ? AntButtonType.primary : AntButtonType.text,
        icon: AntIcon(icon),
        semanticLabel: name,
        onPressed: onPressed,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AntToolbar(
        semanticLabel: 'Text formatting',
        children: [
          _letter(
            AntIcons.boldOutlined,
            'Bold',
            on: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          _letter(
            AntIcons.italicOutlined,
            'Italic',
            on: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          _letter(
            AntIcons.underlineOutlined,
            'Underline',
            on: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const AntToolbarDivider(),
          AntButton(
            type: AntButtonType.text,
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
