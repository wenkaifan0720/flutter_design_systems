/// Lacquer's rows and Deco cards: hairline rows, section heads over a
/// beaded rule, the card with its stepped corners and the theme's frame.
library;

import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The rows and cards page.
Widget kitListsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Rows and Deco cards',
  sections: [
    KitSection(
      title: 'Rows',
      children: [
        LacquerListGroup(
          children: [
            LacquerListTile(
              title: 'The Great Gatsby',
              subtitle: 'F. Scott Fitzgerald',
              below: const LacquerTag('Reading', tone: LacquerTagTone.info),
              trailing: const Icon(LucideIcons.chevronRight),
              onTap: () {},
            ),
            LacquerListTile(
              title: 'Mrs Dalloway',
              subtitle: 'Virginia Woolf',
              trailing: const Icon(LucideIcons.chevronRight),
              onTap: () {},
            ),
            const LacquerListTile(title: 'Pages', value: '304'),
            const LacquerListTile(title: 'Started', value: '9 November'),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Cards',
      note:
          'A card on its own wears the whole of the theme’s frame; repeated '
          'in a list, a quiet card wears the least of it.',
      children: [
        LacquerCard(
          hero: true,
          child: Builder(
            builder: (context) {
              final t = context.lacquerTheme.textTheme;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('The Great Gatsby', style: t.display),
                  const SizedBox(height: LacquerSpacing.small),
                  Text('Page 188 of 304', style: t.secondary),
                  const SizedBox(height: LacquerSpacing.regular),
                  const LacquerProgressBar(value: 0.62),
                ],
              );
            },
          ),
        ),
        LacquerCard(
          onTap: () {},
          semanticLabel: 'This year: 17 of 24 books',
          child: Builder(
            builder: (context) {
              final t = context.lacquerTheme.textTheme;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('This year', style: t.heading),
                  const SizedBox(height: LacquerSpacing.tight),
                  Text('17 of 24 books', style: t.secondary),
                ],
              );
            },
          ),
        ),
        Builder(
          builder: (context) => LacquerCard(
            ornament: LacquerCardOrnament.quiet,
            child: Text(
              'A quiet card: the least of the frame, for a list of many.',
              style: context.lacquerTheme.textTheme.body,
            ),
          ),
        ),
      ],
    ),
  ],
);
