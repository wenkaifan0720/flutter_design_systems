import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'common.dart';

/// Overlays: the keys that open each, and the sheets laid out in place
/// (`#/overlays`).
class OverlaysSheet extends StatefulWidget {
  const OverlaysSheet({super.key});

  @override
  State<OverlaysSheet> createState() => _OverlaysSheetState();
}

class _OverlaysSheetState extends State<OverlaysSheet> {
  final _first = GlobalKey();
  final _second = GlobalKey();
  int? _step;

  List<PolariscopeSheetAction> get _actions => [
    PolariscopeSheetAction(
      'Duplicate',
      icon: const PolariscopeIcon(PolariscopeIcons.copy),
      onPressed: () {},
    ),
    PolariscopeSheetAction(
      'Archive',
      icon: const PolariscopeIcon(PolariscopeIcons.archive),
      onPressed: () {},
    ),
    PolariscopeSheetAction(
      'Delete',
      icon: const PolariscopeIcon(PolariscopeIcons.trash),
      isDestructiveAction: true,
      onPressed: () {},
    ),
  ];

  @override
  Widget build(BuildContext context) => PolariscopeTour(
    step: _step,
    onStepChanged: (s) => setState(() => _step = s),
    steps: [
      PolariscopeTourStep(
        target: _first,
        title: const Text('Open anything'),
        body: const Text('Each key opens an overlay of the same plastic.'),
      ),
      PolariscopeTourStep(
        target: _second,
        title: const Text('Sheets'),
        body: const Text('Sheets rise from the edge; drag them back down.'),
        side: RawPopoverSide.above,
      ),
    ],
    child: SheetPage(
      groups: [
        SheetGroup(
          title: 'Open from a key',
          width: 380,
          children: [
            Wrap(
              key: _first,
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PolariscopeTooltip(
                  message: 'Start a timer',
                  child: PolariscopeIconButton(
                    icon: const PolariscopeIcon(PolariscopeIcons.timer),
                    semanticLabel: 'Timer',
                    onPressed: () {},
                  ),
                ),
                PolariscopeMenu(
                  entries: [
                    PolariscopeMenuEntry(label: 'Rename', onPressed: () {}),
                    PolariscopeMenuEntry(
                      label: 'Move to…',
                      icon: const PolariscopeIcon(PolariscopeIcons.forward),
                      onPressed: () {},
                    ),
                    const PolariscopeMenuEntry.divider(),
                    PolariscopeMenuEntry(
                      label: 'Delete',
                      isDestructiveAction: true,
                      onPressed: () {},
                    ),
                  ],
                  builder: (context, anchor) => PolariscopeButton(
                    onPressed: anchor.toggle,
                    child: const Text('Menu'),
                  ),
                ),
                PolariscopePopover(
                  semanticLabel: 'Filters',
                  builder: (context, anchor) => PolariscopeButton(
                    onPressed: anchor.toggle,
                    child: const Text('Popover'),
                  ),
                  content: (context, close) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Only open tasks'),
                      const SizedBox(height: 12),
                      PolariscopeButton.primary(
                        small: true,
                        onPressed: close,
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                ),
                PolariscopeButton(
                  onPressed: () => showPolariscopeDialog<void>(
                    context: context,
                    builder: (context) => PolariscopeDialog(
                      title: const Text('Discard draft?'),
                      content: const Text('The draft is not saved.'),
                      actions: [
                        PolariscopeButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Keep'),
                        ),
                        PolariscopeButton.primary(
                          isDestructiveAction: true,
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Discard'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Dialog'),
                ),
                PolariscopeButton(
                  onPressed: () => showPolariscopeBottomSheet<void>(
                    context: context,
                    title: const Text('Session'),
                    builder: (context) => const Text(
                      'Deep work, 50 minutes. Notifications are silenced.',
                    ),
                    footer: [
                      PolariscopeButton.primary(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Start'),
                      ),
                    ],
                  ),
                  child: const Text('Bottom sheet'),
                ),
                PolariscopeButton(
                  onPressed: () => showPolariscopeSideSheet<void>(
                    context: context,
                    title: const Text('Filters'),
                    builder: (context) => const Text('Only open tasks'),
                  ),
                  child: const Text('Side sheet'),
                ),
                PolariscopeButton(
                  onPressed: () => showPolariscopeActionSheet(
                    context: context,
                    title: const Text('Field guide'),
                    actions: _actions,
                  ),
                  child: const Text('Action sheet'),
                ),
                PolariscopeButton(
                  onPressed: () => showPolariscopeCommandPalette(
                    context,
                    commands: [
                      PolariscopeCommand(
                        label: 'Start timer',
                        group: 'Time',
                        shortcut: 'S',
                        icon: const PolariscopeIcon(PolariscopeIcons.play),
                        onPressed: () {},
                      ),
                      PolariscopeCommand(
                        label: 'New task',
                        group: 'Tasks',
                        shortcut: 'N',
                        icon: const PolariscopeIcon(PolariscopeIcons.plus),
                        onPressed: () {},
                      ),
                      PolariscopeCommand(
                        label: 'Archive done tasks',
                        group: 'Tasks',
                        icon: const PolariscopeIcon(PolariscopeIcons.archive),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  child: const Text('Commands'),
                ),
                PolariscopeButton(
                  onPressed: () => showPolariscopeToast(
                    context,
                    const Text('Session saved'),
                    actionLabel: const Text('Undo'),
                    onAction: () {},
                  ),
                  child: const Text('Toast'),
                ),
                PolariscopeButton(
                  onPressed: () => setState(() => _step = 0),
                  child: const Text('Tour'),
                ),
              ],
            ),
            PolariscopeHoverCard(
              card: (context) => const Text('Ada Lovelace, analyst, Studio'),
              child: const Text('Hover: @ada'),
            ),
            PolariscopeContextMenu(
              entries: [
                PolariscopeMenuEntry(
                  label: 'Copy',
                  shortcut: 'Ctrl+C',
                  onPressed: () {},
                ),
                PolariscopeMenuEntry(
                  label: 'Share',
                  children: [
                    PolariscopeMenuEntry(label: 'Link', onPressed: () {}),
                    PolariscopeMenuEntry(label: 'Email', onPressed: () {}),
                  ],
                ),
              ],
              child: const PolariscopeCard(
                child: Text('Right-click or long-press here'),
              ),
            ),
          ],
        ),
        SheetGroup(
          title: 'Bottom sheet',
          width: 380,
          children: [
            ScreenFrame(
              height: 280,
              alignment: Alignment.bottomCenter,
              child: PolariscopeSheet(
                key: _second,
                title: const Text('Session'),
                onClose: () {},
                footer: [
                  PolariscopeButton(
                    onPressed: () {},
                    child: const Text('Later'),
                  ),
                  PolariscopeButton.primary(
                    onPressed: () {},
                    child: const Text('Start'),
                  ),
                ],
                child: const Text(
                  'Deep work, 50 minutes. Notifications are silenced.',
                ),
              ),
            ),
            const SizedBox(height: 8),
            PolariscopeActionSheet(
              title: const Text('Field guide'),
              actions: _actions,
              onCancel: () {},
            ),
          ],
        ),
        SheetGroup(
          title: 'Side sheet',
          width: 320,
          children: [
            ScreenFrame(
              height: 420,
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                width: 250,
                child: PolariscopeSideSheet(
                  title: const Text('Filters'),
                  onClose: () {},
                  footer: [
                    PolariscopeButton.primary(
                      onPressed: () {},
                      child: const Text('Apply'),
                    ),
                  ],
                  child: const Text('Only open tasks'),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
