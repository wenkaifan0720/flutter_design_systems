// Text fields: a cut well, its label in small capitals; focus fills the
// corners with pips, an error closes the well's end in the danger ink.
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The fields page.
Widget kitFieldsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Text fields',
  sections: const [
    KitSection(
      title: 'Fields',
      children: [
        CyberdeckTextField(labelText: 'Title', hintText: 'The book\'s title'),
        CyberdeckTextField(
          labelText: 'Author',
          helperText: 'As it reads on the cover.',
        ),
        CyberdeckTextField(
          labelText: 'Search',
          hintText: 'Title, author or shelf',
          leading: Icon(LucideIcons.search),
        ),
        CyberdeckTextField(
          labelText: 'Pages',
          hintText: '304',
          trailing: Text('PP'),
          keyboardType: TextInputType.number,
        ),
      ],
    ),
    KitSection(
      title: 'Wrong and off',
      children: [
        CyberdeckTextField(
          labelText: 'Title',
          errorText: 'Enter a title to save the book',
        ),
        CyberdeckTextField(labelText: 'Shelf code', enabled: false),
      ],
    ),
    KitSection(
      title: 'Note',
      children: [
        CyberdeckTextField(
          labelText: 'Note',
          hintText: 'What stays with you',
          maxLines: 4,
          minLines: 3,
        ),
      ],
    ),
  ],
);
