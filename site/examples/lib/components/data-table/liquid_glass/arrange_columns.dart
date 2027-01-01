import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ArrangeColumns extends StatefulWidget {
  const ArrangeColumns({super.key});

  @override
  State<ArrangeColumns> createState() => _ArrangeColumnsState();
}

class _ArrangeColumnsState extends State<ArrangeColumns> {
  static const files = [
    ('Budget', '12 May', '48 KB', 'Sheet', 'Work'),
    ('Notes of the spring meeting', '3 May', '16 KB', 'Text', 'Work'),
    ('Floor plan', '28 April', '2.1 MB', 'Picture', 'Home'),
  ];

  // Keep it where your app keeps its settings: toJson writes it down.
  var layout = const GlassTableLayout();

  // On a phone the table shows its first column alone: the rest stands under
  // the name there.
  Widget name(String name, String about) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(name),
      Opacity(
        opacity: .6,
        child: Text(about, style: const TextStyle(fontSize: 15)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: LayoutBuilder(
      builder: (context, box) {
        final phone =
            box.maxWidth < 600 && GlassDevice.of(context) == GlassDevice.mobile;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassTable(
              layout: layout,
              onLayoutChanged: (now) => setState(() => layout = now),
              columns: const [
                GlassTableColumn(
                  id: 'name',
                  label: Text('Name'),
                  minWidth: 120,
                  hideable: false,
                ),
                GlassTableColumn(
                  id: 'changed',
                  label: Text('Changed'),
                  width: 130,
                ),
                GlassTableColumn(id: 'size', label: Text('Size'), width: 100),
                GlassTableColumn(id: 'kind', label: Text('Kind'), width: 110),
                GlassTableColumn(
                  id: 'folder',
                  label: Text('Folder'),
                  width: 110,
                  startsHidden: true,
                ),
              ],
              rows: [
                for (final (file, changed, size, kind, folder) in files)
                  GlassTableRow(
                    cells: [
                      phone ? name(file, '$changed, $size') : Text(file),
                      Text(changed),
                      Text(size),
                      Text(kind),
                      Text(folder),
                    ],
                  ),
              ],
            ),
            if (!phone) ...[
              const SizedBox(height: 16),
              GlassButton(
                onPressed: layout == const GlassTableLayout()
                    ? null
                    : () => setState(() => layout = const GlassTableLayout()),
                child: const Text('Reset columns'),
              ),
            ],
          ],
        );
      },
    ),
  );
}
