/// Panels that people arrange, in a card.
library;

import 'package:minimal_ui/minimal_ui.dart';

/// A list beside two open pages, and comments below a closed bar.
class KitDockDemo extends StatefulWidget {
  /// The panels.
  const KitDockDemo({super.key});

  @override
  State<KitDockDemo> createState() => _KitDockDemoState();
}

class _KitDockDemoState extends State<KitDockDemo> {
  static const _start = RawDockLayout(
    RawDockSplit(
      axis: Axis.vertical,
      children: [
        RawDockSplit(
          children: [
            RawDockGroup(['Pages'], extent: 180),
            RawDockGroup(['Route', 'Map', 'Captions'], id: 'open'),
          ],
        ),
        RawDockGroup(['Comments'], extent: 140, expanded: false),
      ],
    ),
  );

  RawDockLayout _layout = _start;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 440,
    child: MinimalCard(
      padding: EdgeInsets.zero,
      child: MinimalDockView(
        layout: _layout,
        onChanged: (next) => setState(() => _layout = next),
        panelOf: (id) => RawDockPanel(
          label: id,
          closable: id != 'Pages',
          builder: (context) => switch (id) {
            'Pages' => ListView(
              children: [
                for (final page in const ['Route', 'Map', 'Captions'])
                  MinimalListTile(
                    title: Text(page),
                    onTap: () => setState(
                      () => _layout = _layout.put(page, near: 'open'),
                    ),
                  ),
              ],
            ),
            'Comments' => const Center(child: Text('No comments yet')),
            _ => ListView(
              padding: const EdgeInsets.all(MinimalSpacing.s16),
              children: [MinimalTextArea(labelText: 'Notes on $id')],
            ),
          },
        ),
        actionsBuilder: (context, group) => group.id == null
            ? null
            : MinimalButton(
                variant: MinimalButtonVariant.ghost,
                size: MinimalButtonSize.small,
                onPressed: _layout == _start
                    ? null
                    : () => setState(() => _layout = _start),
                child: const Text('Reset'),
              ),
        emptyBuilder: (context, group) =>
            const Center(child: Text('No page is open')),
      ),
    ),
  );
}
