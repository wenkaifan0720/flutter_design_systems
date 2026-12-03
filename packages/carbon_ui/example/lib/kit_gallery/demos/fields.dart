import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Text fields: a label over each, help, an error, a glyph, many lines.
Widget kitFieldsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Text fields',
  sections: const [_Fields()],
);

class _Fields extends StatelessWidget {
  const _Fields();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Fields',
    note:
        "Carbon's text input: field on its layer over a 1 px border-strong, "
        'the label above, helper text below. Focus draws the 2 px focus '
        'border round it; an error the 2 px support-error border and the '
        'warning icon inside it.',
    gap: CarbonSpacing.spacing06,
    children: [
      CarbonTextField(
        labelText: 'Title',
        hintText: 'The Salt Orchard',
        onChanged: (_) {},
      ),
      CarbonTextField(
        labelText: 'Author',
        helperText: 'Leave it empty if you don’t know yet',
        onChanged: (_) {},
      ),
      CarbonTextField(
        labelText: 'Pages',
        errorText: 'How many pages? A number above 0',
        onChanged: (_) {},
      ),
      CarbonTextField(
        semanticLabel: 'Search books',
        hintText: 'Search books',
        leading: const CarbonIcon(CarbonIcons.search),
        onChanged: (_) {},
      ),
      CarbonTextField(
        labelText: 'Note',
        hintText: 'What stayed with you?',
        maxLines: 4,
        minLines: 3,
        onChanged: (_) {},
      ),
      const CarbonTextField(
        labelText: 'Shelf',
        hintText: 'Kitchen',
        enabled: false,
      ),
    ],
  );
}
