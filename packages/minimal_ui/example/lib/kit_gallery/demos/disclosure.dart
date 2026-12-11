/// Rows that open, and the hairline between things that are not rows.
library;

import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitDisclosureDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Disclosure & divider',
  sections: [
    kitSection('Accordion', children: [kitSpecimenDisclosureFaq()]),
    kitSection(
      'Accordion · one open at a time',
      children: [kitSpecimenAccordionOneOpen()],
    ),
    kitSection('With a glyph and a line', children: [_disclosureSettings()]),
    kitSection(
      'Divider',
      children: [
        kitSpecimenDividerOr(),
        Builder(
          builder: (context) {
            final t = context.minimalTheme;
            // The rules run the words' line; at large text a word gives
            // way (ellipsized) before the row runs past the page.
            Widget word(String w) => Flexible(
              child: Text(
                w,
                style: t.body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
            return SizedBox(
              height: MediaQuery.textScalerOf(context).scale(24),
              child: Row(
                children: [
                  word('Edit'),
                  const MinimalDivider.vertical(),
                  word('Share'),
                  const MinimalDivider.vertical(),
                  word('Archive'),
                ],
              ),
            );
          },
        ),
      ],
    ),
  ],
);

// --- specimens ---------------------------------------------------------------

/// Three questions, the first open.
Widget kitSpecimenDisclosureFaq() => Builder(
  builder: (context) {
    final t = context.minimalTheme;
    Widget answer(String s) => Text(s, style: t.bodySmall.c(t.mutedForeground));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MinimalDisclosure(
          title: Text('Can I change plans later?'),
          initiallyExpanded: true,
          child: answer(
            'Yes. A change takes effect at the next billing date, and unused '
            'time is credited.',
          ),
        ),
        MinimalDisclosure(
          title: Text('Who can see my projects?'),
          child: answer('Members of the workspace, and guests you invite.'),
        ),
        MinimalDisclosure(
          title: Text('Can I export my history?'),
          child: answer('Yes, as a CSV file from Settings, at any time.'),
        ),
      ],
    );
  },
);

/// Plans, one open at a time: opening one closes the one before; arrows,
/// Home and End move between the titles.
Widget kitSpecimenAccordionOneOpen() => Builder(
  builder: (context) {
    final t = context.minimalTheme;
    Widget answer(String s) => Text(s, style: t.bodySmall.c(t.mutedForeground));
    return MinimalAccordion<String>(
      multiple: false,
      initiallyExpanded: const {'Delivery'},
      children: [
        MinimalDisclosure(
          value: 'Delivery',
          title: Text('Delivery times'),
          child: answer('Orders placed before 2 pm leave the same day.'),
        ),
        MinimalDisclosure(
          value: 'Returns',
          title: Text('Returns'),
          child: answer('Send it back within 30 days, at no cost.'),
        ),
        MinimalDisclosure(
          value: 'Payment',
          title: Text('Payment'),
          child: answer('Cards, bank transfer and gift codes.'),
        ),
      ],
    );
  },
);

/// Settings that open: each row led by its glyph, a line under its title.
/// A list whose rows all carry a glyph keeps one keyline. The gallery's own
/// section, not a specimen.
Widget _disclosureSettings() => Builder(
  builder: (context) {
    final t = context.minimalTheme;
    Widget answer(String s) => Text(s, style: t.bodySmall.c(t.mutedForeground));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MinimalDisclosure(
          title: Text('Reminders'),
          subtitle: Text('Times, sounds, quiet hours'),
          icon: Icon(LucideIcons.bell),
          child: answer('Each habit keeps its own reminder time.'),
        ),
        MinimalDisclosure(
          title: Text('Advanced'),
          subtitle: Text('Webhooks, API keys, audit log'),
          icon: Icon(LucideIcons.settings2),
          child: answer('Developer settings live here.'),
        ),
      ],
    );
  },
);

/// A form's "or" between two ways in.
Widget kitSpecimenDividerOr() => const MinimalDivider(label: Text('or'));
