/// Fluent 2's Tooltip (live on icon-only commands, and its bubble drawn
/// in place, normal and inverted, with and without the arrow), the
/// Popover surface (Fluent 2's flyout) in its three appearances, opened
/// from a control, the TeachingPopover drawn in place and opened at a
/// control, and a tour of teaching popovers walking three steps.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

Widget kitPopoverDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Tooltip & popover',
  sections: [
    kitSection(
      'Tooltips (rest the pointer or long-press)',
      children: [
        kitRow([
          for (final (icon, name) in const [
            (Fluent2Icons.share, 'Share'),
            (Fluent2Icons.pin, 'Pin to the top of Files'),
            (Fluent2Icons.delete, 'Move to the recycle bin'),
          ])
            Fluent2Tooltip(
              message: name,
              child: Fluent2IconButton(
                Fluent2Icon(icon),
                semanticLabel: name,
                onPressed: () {},
              ),
            ),
          Fluent2Tooltip(
            message: 'Copy link',
            appearance: Fluent2TooltipAppearance.inverted,
            position: Fluent2TooltipPosition.below,
            withArrow: true,
            child: Fluent2IconButton(
              Fluent2Icon(Fluent2Icons.link),
              semanticLabel: 'Copy link',
              onPressed: () {},
            ),
          ),
        ]),
      ],
    ),
    kitSection('Tooltip bubbles', children: [_tooltipBubbles()]),
    kitSection('Popover surfaces', children: [_flyouts()]),
    kitSection('Opened from a control', children: [const _OpenFlyout()]),
    kitSection('Hover card', children: [_hoverCard()]),
    kitSection(
      'Teaching popover',
      children: [
        kitSpecimenTeachingPopover(),
        kitSpecimenTeachingPopoverStep(),
      ],
    ),
    kitSection('A tour step', children: [const _OpenTour()]),
    kitSection('Tour', children: [const _Tour()]),
  ],
);

/// A person's card, opened by a pointer resting on their name (or the
/// keyboard's focus, or a long press).
Widget _hoverCard() => Builder(
  builder: (context) {
    final t = context.fluent2Theme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Reviewed by ', style: t.body1.c(t.textPrimary)),
        Fluent2Popover(
          semanticLabel: 'Mara Okafor',
          openOnHover: true,
          trigger: (_, toggle) =>
              Fluent2Link(Text('Mara Okafor'), onPressed: toggle, inline: true),
          content: const Fluent2Persona(
            name: 'Mara Okafor',
            secondary: Text('Design lead · Seattle'),
          ),
        ),
      ],
    );
  },
);

/// The tooltip's bubble, normal and inverted, the arrow on one.
Widget _tooltipBubbles() => kitRow([
  const Fluent2TooltipBubble(message: 'Share'),
  Fluent2TooltipBubble(
    message: 'Launch plan.docx, edited 2h ago by Kai Tanaka',
    placement: Fluent2ArrowPlacement()..offset = 40,
  ),
  Fluent2TooltipBubble(
    message: 'Copy link',
    appearance: Fluent2TooltipAppearance.inverted,
    placement: Fluent2ArrowPlacement()
      ..isAbove = false
      ..offset = 24,
  ),
]);

/// The surface in its three appearances, the arrow up on the first.
Widget _flyouts() => Builder(
  builder: (context) {
    final t = context.fluent2Theme;
    Widget words(String text, Color ink) => Text(text, style: t.body1.c(ink));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Fluent2Spacing.l,
      children: [
        Fluent2Flyout(
          arrowAt: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: Fluent2Spacing.s,
            children: [
              Text('Shared with 4 people', style: t.subtitle2.c(t.textPrimary)),
              words('Ines, Kai, Mara and Priya can edit.', t.textSecondary),
            ],
          ),
        ),
        Fluent2Flyout(
          appearance: Fluent2FlyoutAppearance.brand,
          child: words(
            'Meetings start in 5 minutes.',
            t.colors.neutralForegroundOnBrand,
          ),
        ),
        Fluent2Flyout(
          appearance: Fluent2FlyoutAppearance.inverted,
          size: Fluent2FlyoutSize.small,
          child: words(
            'Saved to Northwind',
            t.colors.neutralForegroundStaticInverted,
          ),
        ),
      ],
    );
  },
);

/// A single tip pointing up at its control, in the brand.
Widget kitSpecimenTeachingPopover() => Fluent2TeachingPopover(
  title: Text('Pin your files'),
  body: Text('Pinned files stay at the top of Files for everyone on the team.'),
  secondaryLabel: Text('Not now'),
  onSecondaryPressed: () {},
  onPrimaryPressed: () {},
  onDismiss: () {},
  arrowAt: 40,
);

/// A tour's second step on the neutral surface, pointing down at its
/// control.
Widget kitSpecimenTeachingPopoverStep() => Fluent2TeachingPopover(
  title: Text('Channels keep work together'),
  body: Text('Start one for each project; its files and chat stay in it.'),
  appearance: Fluent2FlyoutAppearance.neutral,
  secondaryLabel: Text('Back'),
  onSecondaryPressed: () {},
  primaryLabel: Text('Next'),
  onPrimaryPressed: () {},
  onDismiss: () {},
  step: 2,
  steps: 3,
  arrowAt: 48,
  arrowUp: false,
);

class _OpenFlyout extends StatelessWidget {
  const _OpenFlyout();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Builder(
      builder: (context) => Fluent2Button(
        icon: Fluent2Icon(Fluent2Icons.people),
        onPressed: () => Fluent2Flyout.show<void>(
          context,
          label: 'Access',
          preferBelow: true,
          builder: (context) {
            final t = context.fluent2Theme;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: Fluent2Spacing.s,
              children: [
                Text('Design channel', style: t.subtitle2.c(t.textPrimary)),
                Text(
                  'Everyone in Design can open and edit this file.',
                  style: t.body1.c(t.textSecondary),
                ),
              ],
            );
          },
        ),
        child: Text('Who can see this'),
      ),
    ),
  );
}

class _OpenTour extends StatelessWidget {
  const _OpenTour();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Builder(
      builder: (context) => Fluent2Button(
        icon: Fluent2Icon(Fluent2Icons.add),
        appearance: Fluent2ButtonAppearance.primary,
        onPressed: () => Fluent2TeachingPopover.show(
          context,
          title: 'Channels keep work together',
          body: 'Start one for each project; files and chat stay in it.',
          secondaryLabel: 'Back',
          primaryLabel: 'Next',
          step: 2,
          steps: 3,
        ),
        child: Text('New channel'),
      ),
    ),
  );
}

// A tour of two keys and a last word: Take the tour starts it.
class _Tour extends StatefulWidget {
  const _Tour();

  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> {
  final _search = GlobalKey();
  final _newTask = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => Fluent2Tour(
    steps: [
      Fluent2TourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      Fluent2TourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const Fluent2TourStep(
        title: 'All set',
        body: 'Take the tour again from Help at any time.',
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        Fluent2Button(key: _search, onPressed: () {}, child: Text('Search')),
        Fluent2Button(key: _newTask, onPressed: () {}, child: Text('New task')),
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          onPressed: () => setState(() => _step = 0),
          child: Text('Take the tour'),
        ),
      ],
    ),
  );
}
