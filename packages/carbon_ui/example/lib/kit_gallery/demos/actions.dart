import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Button groups, the split button, links and keyboard keys.
Widget kitActionsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Button groups and links',
  sections: const [_Groups(), _Links()],
);

class _Groups extends StatelessWidget {
  const _Groups();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Button group and split button',
    note: 'Several actions held as one; the split button keeps its other actions behind its chevron.',
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CarbonButtonGroup(
          items: [
            CarbonButtonGroupItem(label: 'Copy', onPressed: () {}),
            CarbonButtonGroupItem(label: 'Share', onPressed: () {}),
            CarbonButtonGroupItem(label: 'Print', onPressed: () {}),
          ],
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CarbonSplitButton(
          label: const Text('Save'),
          onPressed: () {},
          actions: [
            CarbonSplitAction(label: 'Save a copy', onPressed: () {}),
            CarbonSplitAction(label: 'Save as a draft', onPressed: () {}),
          ],
        ),
      ),
    ],
  );
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Links and keys',
    note: "Carbon's link in the interactive blue, and keys as a shortcut shows them.",
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CarbonLink(
          const Text('Forgot your password?'),
          onPressed: () {},
        ),
      ),
      const KitRow(children: [CarbonKbd(Text('Ctrl')), CarbonKbd(Text('K'))]),
    ],
  );
}
