import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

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
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HyperToolbar(
            semanticLabel: 'Text formatting',
            children: [
              HyperIconButton.plain(
                icon: const Text('B', semanticsLabel: ''),
                semanticLabel: 'Bold',
                isSelected: bold,
                onPressed: () => setState(() => bold = !bold),
              ),
              HyperIconButton.plain(
                icon: const Text('I', semanticsLabel: ''),
                semanticLabel: 'Italic',
                isSelected: italic,
                onPressed: () => setState(() => italic = !italic),
              ),
              HyperIconButton.plain(
                icon: const Text(
                  'U',
                  semanticsLabel: '',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                semanticLabel: 'Underline',
                isSelected: underline,
                onPressed: () => setState(() => underline = !underline),
              ),
              const HyperToolbarDivider(),
              HyperButton.text(
                onPressed: () =>
                    setState(() => bold = italic = underline = false),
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
      ),
    ),
  );
}
