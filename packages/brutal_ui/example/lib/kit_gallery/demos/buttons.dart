import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// Buttons: framed, filled with the signal colour, text; icon buttons;
/// each pressed into its shadow, off, and destructive.
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: [
    KitSection(
      title: 'Kinds',
      note:
          'Framed for most things; filled with the signal colour for the one '
          'thing a screen is for; text for the least.',
      children: [
        KitRow(
          children: [
            BrutalButton.filled(
              onPressed: () {},
              child: const Text('Buy tickets'),
            ),
            BrutalButton(onPressed: () {}, child: const Text('Save')),
            BrutalButton.text(onPressed: () {}, child: const Text('Details')),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'With a glyph',
      children: [
        KitRow(
          children: [
            BrutalButton.filled(
              onPressed: () {},
              icon: const Icon(LucideIcons.ticket),
              child: const Text('Get tickets'),
            ),
            BrutalButton(
              onPressed: () {},
              icon: const Icon(LucideIcons.share2),
              child: const Text('Share'),
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Destructive',
      children: [
        KitRow(
          children: [
            BrutalButton.filled(
              onPressed: () {},
              isDestructiveAction: true,
              child: const Text('Cancel ticket'),
            ),
            BrutalButton(
              onPressed: () {},
              isDestructiveAction: true,
              child: const Text('Remove card'),
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Off',
      note: 'No shadow, grey rule: nothing to press.',
      children: [
        KitRow(
          children: [
            BrutalButton.filled(onPressed: null, child: Text('Pay')),
            BrutalButton(onPressed: null, child: Text('Save')),
            BrutalButton.text(onPressed: null, child: Text('Details')),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Icon buttons',
      note: 'Square, 48 px. Chosen, it turns over to ink.',
      children: [
        KitRow(
          children: [
            BrutalIconButton(
              onPressed: () {},
              icon: const Icon(LucideIcons.heart),
              tooltip: 'Save event',
            ),
            BrutalIconButton(
              onPressed: () {},
              isSelected: true,
              icon: const Icon(LucideIcons.heart),
              tooltip: 'Saved',
            ),
            BrutalIconButton.plain(
              onPressed: () {},
              icon: const Icon(LucideIcons.ellipsis),
              tooltip: 'More',
            ),
            const BrutalIconButton(
              onPressed: null,
              icon: Icon(LucideIcons.share2),
              tooltip: 'Share',
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Split button',
      note:
          'The main action and a menu of other ways to do it: two faces, '
          'each with its own shadow and press. The menu half stays pressed '
          'while its menu is open.',
      children: [
        KitRow(
          children: [
            BrutalSplitButton(
              filled: true,
              onPressed: () {},
              actions: [
                BrutalMenuItem(
                  label: const Text('Buy as a gift'),
                  onPressed: () {},
                ),
                BrutalMenuItem(
                  label: const Text('Hold for a day'),
                  onPressed: () {},
                ),
              ],
              child: const Text('Buy tickets'),
            ),
            BrutalSplitButton(
              onPressed: () {},
              actions: [
                BrutalMenuItem(
                  label: const Text('As a calendar file'),
                  icon: const Icon(LucideIcons.calendar),
                  onPressed: () {},
                ),
                BrutalMenuItem(
                  label: const Text('As a PDF'),
                  icon: const Icon(LucideIcons.fileText),
                  onPressed: () {},
                ),
                const BrutalMenuItem(label: Text('To wallet'), onPressed: null),
              ],
              child: const Text('Export'),
            ),
            const BrutalSplitButton(
              onPressed: null,
              actions: [],
              child: Text('Export'),
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Toolbar',
      note:
          'Cells on shared rules in one raised strip; a pressed cell goes '
          'ink.',
      children: [
        BrutalButtonGroup(
          semanticLabel: 'Ticket',
          items: [
            BrutalButtonGroupItem(
              label: const Text('Print'),
              icon: const Icon(LucideIcons.printer),
              onPressed: () {},
            ),
            BrutalButtonGroupItem(
              label: const Text('Share'),
              icon: const Icon(LucideIcons.share2),
              onPressed: () {},
            ),
            const BrutalButtonGroupItem(
              label: Text('Transfer'),
              icon: Icon(LucideIcons.arrowLeftRight),
              onPressed: null,
            ),
          ],
        ),
        BrutalButtonGroup(
          semanticLabel: 'Zoom',
          items: [
            BrutalButtonGroupItem(
              icon: const Icon(LucideIcons.minus),
              tooltip: 'Zoom out',
              onPressed: () {},
            ),
            BrutalButtonGroupItem(label: const Text('100%'), onPressed: () {}),
            BrutalButtonGroupItem(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Zoom in',
              onPressed: () {},
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Toggles',
      note:
          'A flat strip whose cells stay ink while they are on: several at '
          'once, or one of a set.',
      children: [_Toggles()],
    ),
    KitSection(
      title: 'Links',
      note: 'Underlined words; a press inverts them.',
      children: [
        KitRow(
          children: [
            BrutalLink(const Text('Terms of sale'), onPressed: () {}),
            BrutalLink(const Text('How refunds work'), onPressed: () {}),
            const BrutalLink(Text('Venue map'), onPressed: null),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Keys',
      note: 'Keys as small raised caps, for a shortcut beside its command.',
      children: [
        KitRow(
          children: [
            BrutalKbd(['⌘', 'K'], semanticLabel: 'Command K'),
            BrutalKbd(['Ctrl', 'Shift', 'P'], semanticLabel: 'Control Shift P'),
            BrutalKbd(['Esc'], semanticLabel: 'Escape'),
          ],
        ),
      ],
    ),
  ],
);

class _Toggles extends StatefulWidget {
  const _Toggles();

  @override
  State<_Toggles> createState() => _TogglesState();
}

class _TogglesState extends State<_Toggles> {
  Set<String> _style = {'bold'};
  Set<String> _view = {'list'};

  static const _glyphs = {
    'bold': LucideIcons.bold,
    'italic': LucideIcons.italic,
    'underline': LucideIcons.underline,
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      BrutalToggleGroup<String>(
        semanticLabel: 'Text style',
        options: const ['bold', 'italic', 'underline'],
        selected: _style,
        onSelectionChanged: (next) => setState(() => _style = next),
        labelOf: (s) => s,
        iconOf: (s) => Icon(_glyphs[s]!),
      ),
      const SizedBox(height: BrutalSpacing.regular),
      BrutalToggleGroup<String>(
        semanticLabel: 'View',
        options: const ['list', 'grid', 'map'],
        selected: _view,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => _view = next),
        labelOf: (s) => '${s[0].toUpperCase()}${s.substring(1)}',
      ),
      const SizedBox(height: BrutalSpacing.regular),
      BrutalToggleGroup<String>(
        semanticLabel: 'View',
        options: const ['list', 'grid', 'map'],
        selected: const {'grid'},
        onSelectionChanged: null,
        labelOf: (s) => '${s[0].toUpperCase()}${s.substring(1)}',
      ),
    ],
  );
}

Widget kitSpecimenButton() => Builder(
  builder: (context) => KitRow(
    children: [
      BrutalButton.filled(
        onPressed: () => kitFeedback(context, 'Two tickets held.'),
        icon: const Icon(LucideIcons.ticket),
        child: const Text('Get tickets'),
      ),
      BrutalButton(
        onPressed: () => kitFeedback(context, 'Saved for later.'),
        child: const Text('Save'),
      ),
      BrutalButton.text(
        onPressed: () => kitFeedback(context, 'The details open here.'),
        child: const Text('Details'),
      ),
    ],
  ),
);

Widget kitSpecimenIconButton() => kitState(
  true,
  (context, saved, change) => KitRow(
    children: [
      BrutalIconButton(
        onPressed: () => change(!saved),
        isSelected: saved,
        icon: const Icon(LucideIcons.heart),
        tooltip: saved ? 'Saved' : 'Save',
      ),
      BrutalIconButton(
        onPressed: () => kitFeedback(context, 'Link copied.'),
        icon: const Icon(LucideIcons.share2),
        tooltip: 'Share',
      ),
      BrutalIconButton.plain(
        onPressed: () => kitFeedback(context, 'More open here.'),
        icon: const Icon(LucideIcons.ellipsis),
        tooltip: 'More',
      ),
    ],
  ),
);

Widget kitSpecimenSplitButton() => Builder(
  builder: (context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: BrutalSplitButton(
      onPressed: () => kitFeedback(context, 'Link copied.'),
      actions: [
        BrutalMenuItem(
          label: const Text('Copy link'),
          icon: const Icon(LucideIcons.link),
          onPressed: () => kitFeedback(context, 'Link copied.'),
        ),
        BrutalMenuItem(
          label: const Text('Send by email'),
          icon: const Icon(LucideIcons.mail),
          onPressed: () => kitFeedback(context, 'Email written.'),
        ),
      ],
      child: const Text('Share'),
    ),
  ),
);

Widget kitSpecimenFloatingButton() => Builder(
  builder: (context) => Padding(
    padding: const EdgeInsets.all(BrutalSpacing.large),
    child: Align(
      alignment: AlignmentDirectional.centerEnd,
      child: BrutalFloatingButton(
        onPressed: () => kitFeedback(context, 'A new event.'),
        icon: const Icon(LucideIcons.plus),
        tooltip: 'New event',
        label: const Text('New event'),
      ),
    ),
  ),
);

Widget kitSpecimenButtonGroup() => Builder(
  builder: (context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: BrutalButtonGroup(
      semanticLabel: 'Seats',
      items: [
        BrutalButtonGroupItem(
          onPressed: () => kitFeedback(context, 'One seat fewer.'),
          label: const Text('Fewer'),
        ),
        BrutalButtonGroupItem(
          onPressed: () => kitFeedback(context, 'Seats held.'),
          label: const Text('Hold'),
        ),
        BrutalButtonGroupItem(
          onPressed: () => kitFeedback(context, 'One seat more.'),
          label: const Text('More'),
        ),
      ],
    ),
  ),
);

Widget kitSpecimenToggleGroup() => kitState<Set<String>>(
  const {'Music'},
  (context, chosen, change) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: BrutalToggleGroup<String>(
      semanticLabel: 'Kinds of night',
      options: const ['Music', 'Talks', 'Film'],
      selected: chosen,
      onSelectionChanged: change,
      labelOf: (s) => s,
    ),
  ),
);

Widget kitSpecimenLink() => Builder(
  builder: (context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: BrutalLink(
      const Text('Refund terms'),
      onPressed: () => kitFeedback(context, 'The terms open here.'),
    ),
  ),
);

Widget kitSpecimenKbd() => const Align(
  alignment: AlignmentDirectional.centerStart,
  child: BrutalKbd(['Ctrl', 'K']),
);
