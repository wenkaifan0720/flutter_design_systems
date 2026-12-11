// Live overlays for the captures: a toast, a dialog, an open select, and
// a text field holding a selection. Each opens on the first frame.
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// Shows [kind] once the page is up: toast, dialog, menu or field.
class OverlaySheet extends StatefulWidget {
  /// The sheet for [kind].
  const OverlaySheet({super.key, required this.kind});

  /// Which overlay.
  final String kind;

  @override
  State<OverlaySheet> createState() => _OverlaySheetState();
}

class _OverlaySheetState extends State<OverlaySheet> {
  String? _shelf = 'guide';
  final _words = TextEditingController(text: 'Proof the studio map');
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (widget.kind) {
        case 'toast':
          showPixelToast(
            context,
            const Text('1h 42m on Proof the studio map'),
            title: const Text('Timer stopped'),
            actionLabel: const Text('Undo'),
            onAction: () {},
            persist: true,
          );
        case 'dialog':
          showPixelDialog<void>(
            context: context,
            builder: (context) => PixelDialog(
              title: const Text('Delete this task?'),
              content: const Text(
                'Its time blocks and notes go with it. This cannot be undone.',
              ),
              actions: [
                PixelButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Keep'),
                ),
                PixelButton.primary(
                  isDestructiveAction: true,
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
        case 'field':
          _focus.requestFocus();
          _words.selection = const TextSelection(
            baseOffset: 10,
            extentOffset: 16,
          );
      }
    });
  }

  @override
  void dispose() {
    _words.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return Padding(
      padding: EdgeInsets.all(grid.art(12)),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: grid.art(150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PixelSelect<String>(
                labelText: 'Project',
                items: const [
                  PixelSelectItem(value: 'open', label: 'Open studio'),
                  PixelSelectItem(value: 'guide', label: 'Field guide'),
                  PixelSelectItem(value: 'work', label: 'Workshop series'),
                  PixelSelectItem(
                    value: 'arch',
                    label: 'Archive',
                    enabled: false,
                  ),
                ],
                value: _shelf,
                onChanged: (v) => setState(() => _shelf = v),
              ),
              const PixelGapY(8),
              PixelTextField(
                labelText: 'Task',
                controller: _words,
                focusNode: _focus,
                helperText: 'Shown on the timer',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
