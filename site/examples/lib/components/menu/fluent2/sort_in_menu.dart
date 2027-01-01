import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SortInMenu extends StatefulWidget {
  const SortInMenu({super.key});
  @override
  State<SortInMenu> createState() => _SortInMenuState();
}

class _SortInMenuState extends State<SortInMenu> {
  String order = 'Name';
  bool details = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Builder(
        builder: (anchor) => Fluent2MenuButton(
          onPressed: () async {
            final choice = await Fluent2Menu.show<String>(
              anchor,
              semanticLabel: 'View',
              items: [
                Fluent2MenuItem('Details', 'Details', checked: details),
                Fluent2MenuItem(
                  'Sort by',
                  'Sort by',
                  children: [
                    for (final sort in ['Name', 'Date', 'Size'])
                      Fluent2MenuItem(
                        sort,
                        sort,
                        checked: order == sort,
                        isRadio: true,
                      ),
                  ],
                ),
              ],
            );
            if (!mounted || choice == null) return;
            setState(
              () => choice == 'Details' ? details = !details : order = choice,
            );
          },
          child: const Text('View'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sorted by $order, ${details ? 'with' : 'without'} details'),
    ],
  );
}
