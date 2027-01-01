import 'package:minimal_ui/minimal_ui.dart';

class ArrangePanels extends StatefulWidget {
  const ArrangePanels({super.key});
  @override
  State<ArrangePanels> createState() => _ArrangePanelsState();
}

class _ArrangePanelsState extends State<ArrangePanels> {
  final pages = ['Route', 'Map', 'Captions'];
  var layout = const RawDockLayout(
    RawDockSplit(
      children: [
        RawDockGroup(['Pages'], extent: 160),
        RawDockGroup(['Route', 'Map'], id: 'open'),
      ],
    ),
  );

  void open(String page) =>
      setState(() => layout = layout.put(page, near: 'open'));

  void add() {
    pages.add('Page ${pages.length + 1}');
    open(pages.last);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 400,
    child: MinimalCard(
      padding: EdgeInsets.zero,
      child: MinimalDockView(
        layout: layout,
        onChanged: (next) => setState(() => layout = next),
        panelOf: (id) => id == 'Pages'
            ? RawDockPanel(
                label: id,
                builder: (context) => ListView(
                  children: [
                    for (final page in pages)
                      MinimalListTile(
                        title: Text(page),
                        onTap: () => open(page),
                      ),
                  ],
                ),
              )
            : RawDockPanel(
                label: id,
                closable: true,
                builder: (context) => ListView(
                  padding: const EdgeInsets.all(16),
                  children: [MinimalTextArea(labelText: 'Notes on $id')],
                ),
              ),
        trailingBuilder: (context, group) => group.id != 'open'
            ? null
            : MinimalIconButton(
                const MinimalGlyph(RawGlyph.add),
                semanticLabel: 'New page',
                size: MinimalButtonSize.small,
                onPressed: add,
              ),
        emptyBuilder: (context, group) =>
            const Center(child: Text('No page is open')),
      ),
    ),
  );
}
