import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseView extends StatefulWidget {
  const ChooseView({super.key});

  @override
  State<ChooseView> createState() => _ChooseViewState();
}

class _ChooseViewState extends State<ChooseView> {
  final shown = {'Names'};
  String done = 'none';

  void act(String what) => setState(() => done = what);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassMenu(
        semanticLabel: 'Photo options',
        items: [
          GlassMenuItem.icons([
            GlassMenuItem(
              label: 'Copy',
              icon: const Icon(CupertinoIcons.doc_on_doc),
              onPressed: () => act('Copied'),
            ),
            GlassMenuItem(
              label: 'Share',
              icon: const Icon(CupertinoIcons.share),
              onPressed: () => act('Shared'),
            ),
          ]),
          const GlassMenuItem.heading('Show'),
          for (final what in ['Names', 'Dates'])
            GlassMenuItem(
              label: what,
              checked: shown.contains(what),
              closeOnActivate: false,
              onPressed: () => setState(
                () =>
                    shown.contains(what) ? shown.remove(what) : shown.add(what),
              ),
            ),
        ],
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text('Photo options'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Shown: ${shown.isEmpty ? 'nothing' : shown.join(', ')}'),
      Text('Last action: $done', textAlign: TextAlign.center),
    ],
  );
}
