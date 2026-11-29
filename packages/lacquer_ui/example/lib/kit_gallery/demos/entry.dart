/// Lacquer's entry fields: the text area, search, password, add-ons, a
/// code, a number, a combobox, tags and a file drop, each in its sunk well.
library;

import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import '../kit.dart';

/// The entry fields page.
Widget kitEntryDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Entry fields',
  sections: [
    const KitSection(
      title: 'Words',
      maxWidth: 480,
      children: [
        LacquerTextArea(
          labelText: 'Note',
          hintText: 'What stayed with you',
          helperText: 'Kept with the page you are on',
        ),
        LacquerSearchField(hintText: 'Search the library'),
        LacquerPasswordField(labelText: 'Password'),
        LacquerInputGroup(
          labelText: 'Daily goal',
          prefixText: 'about',
          suffixText: 'pages',
        ),
      ],
    ),
    KitSection(
      title: 'Codes and numbers',
      maxWidth: 480,
      children: [
        const LacquerOtpField(length: 6, semanticLabel: 'Sign-in code'),
        const LacquerOtpField(
          length: 6,
          isError: true,
          semanticLabel: 'Wrong code',
        ),
        KitLive<double?>(
          initial: 2,
          builder: (context, v, set) => LacquerNumberField(
            value: v,
            min: 1,
            max: 20,
            semanticLabel: 'Copies',
            onChanged: set,
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Choosing as you type',
      maxWidth: 480,
      children: [
        const LacquerCombobox<String>(
          labelText: 'Author',
          options: ['Austen', 'Baldwin', 'Morrison', 'Woolf'],
        ),
        KitLive<List<String>>(
          initial: const ['Poetry'],
          builder: (context, tags, set) => LacquerTagInput<String>(
            labelText: 'Shelves',
            values: tags,
            options: const ['Essays', 'Fiction', 'Poetry', 'Plays'],
            onCreate: (text) => text,
            onChanged: set,
          ),
        ),
      ],
    ),
    KitSection(
      title: 'File drop',
      maxWidth: 480,
      children: [
        LacquerFileDrop(
          labelText: 'Cover',
          hintText: 'A JPEG, up to 5 MB',
          files: const ['orlando-cover.jpg'],
          onChoose: () {},
          onRemove: (_) {},
        ),
      ],
    ),
  ],
);
