import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// The menu, the popover and the tooltip.
Widget kitPopoversDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Menus and tooltips',
  sections: const [_Menus()],
);

class _Menus extends StatelessWidget {
  const _Menus();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Overflow menu, popover and tooltip',
    note: "Carbon's overflow menu on layer 01, a popover from its trigger, and a tooltip on focus or hover.",
    children: [
      KitRow(
        children: [
          CarbonMenu(
            items: [
              CarbonMenuItem(label: 'Rename', onPressed: () {}),
              CarbonMenuItem(label: 'Move to shelf', onPressed: () {}),
              CarbonMenuItem(label: 'Remove', onPressed: () {}),
            ],
            builder: (context, toggle, open) => CarbonIconButton(
              icon: const CarbonIcon(CarbonIcons.overflowMenuHorizontal),
              semanticLabel: 'More',
              onPressed: toggle,
            ),
          ),
          CarbonPopover(
            builder: (context, toggle, open) =>
                CarbonButton(onPressed: toggle, child: const Text('Streak')),
            content: (context, close) => const Text('Nine days running'),
          ),
          const CarbonTooltip(
            message: 'Pages read today',
            child: Text('42 pages'),
          ),
        ],
      ),
    ],
  );
}
