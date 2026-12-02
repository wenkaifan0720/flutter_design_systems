/// Lacquer's fields: a sunk well, the polished band of focus inside it,
/// the vermilion seal of an error; the select's lacquer menu.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The fields page.
Widget kitFieldsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Fields and selects',
  sections: const [
    KitSection(
      title: 'Text fields',
      maxWidth: 440,
      gap: LacquerSpacing.large,
      children: [_Fields()],
    ),
    KitSection(title: 'Select', maxWidth: 440, children: [_Select()]),
  ],
);

class _Fields extends StatelessWidget {
  const _Fields();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LacquerTextField(labelText: 'Title', hintText: 'As on the cover'),
      SizedBox(height: LacquerSpacing.large),
      LacquerTextField(
        labelText: 'Search the library',
        hintText: 'Title or author',
        leading: Icon(LucideIcons.search),
      ),
      SizedBox(height: LacquerSpacing.large),
      LacquerTextField(
        labelText: 'Pages',
        helperText: 'From the last numbered page.',
      ),
      SizedBox(height: LacquerSpacing.large),
      LacquerTextField(
        labelText: 'Title',
        errorText: 'Give the book its title.',
      ),
      SizedBox(height: LacquerSpacing.large),
      LacquerTextField(
        labelText: 'Library card',
        hintText: 'Linked by your library',
        enabled: false,
      ),
      SizedBox(height: LacquerSpacing.large),
      LacquerTextField(
        labelText: 'A note',
        hintText: 'What stayed with you',
        maxLines: 4,
        minLines: 3,
      ),
    ],
  );
}

class _Select extends StatefulWidget {
  const _Select();

  @override
  State<_Select> createState() => _SelectState();
}

class _SelectState extends State<_Select> {
  String? _shelf = 'reading';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LacquerSelect<String>(
        labelText: 'Shelf',
        value: _shelf,
        items: const [
          LacquerSelectItem(value: 'reading', label: Text('Reading')),
          LacquerSelectItem(value: 'finished', label: Text('Finished')),
          LacquerSelectItem(value: 'wishlist', label: Text('Wishlist')),
          LacquerSelectItem(
            value: 'lent',
            label: Text('Lent out'),
            enabled: false,
          ),
        ],
        onChanged: (v) => setState(() => _shelf = v),
      ),
      const SizedBox(height: LacquerSpacing.large),
      const LacquerSelect<String>(
        labelText: 'Branch',
        hintText: 'Linked by your library',
        value: null,
        items: [],
        onChanged: null,
      ),
    ],
  );
}
