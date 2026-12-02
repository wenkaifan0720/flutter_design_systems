/// The raised surfaces' show functions ([showFrostedDialog],
/// [showFrostedActionSheet], [showFrostedMenu], [showFrostedSnackBar]) and
/// [FrostedTooltip], each opened from a button, with the action sheet's
/// card drawn in place.
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitRaiseDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'Raised surfaces',
  sections: [
    kitSection(
      'Opened from a button',
      children: [
        Builder(
          builder: (context) => kitRow([
            FrostedButton.glass(
              onPressed: () => showFrostedDialog<void>(
                context,
                builder: (dialog) => FrostedDialog(
                  title: Text('Archive this project?'),
                  message: Text(
                    'You can restore it from Archived at any time.',
                  ),
                  actions: [
                    FrostedButton.glass(
                      onPressed: () => Navigator.of(dialog).pop(),
                      child: Text('Cancel'),
                    ),
                    FrostedButton(
                      onPressed: () => Navigator.of(dialog).pop(),
                      child: Text('Archive'),
                    ),
                  ],
                ),
              ),
              child: Text('Dialog'),
            ),
            FrostedButton.glass(
              onPressed: () => showFrostedActionSheet<String>(
                context,
                builder: (_) => _sheet,
              ),
              child: Text('Action sheet'),
            ),
            Builder(
              builder: (anchor) => FrostedButton.glass(
                onPressed: () => showFrostedMenu<String>(
                  anchor,
                  items: const [
                    FrostedMenuItem('rename', Text('Rename')),
                    FrostedMenuItem('move', Text('Move to…')),
                    FrostedMenuItem('delete', Text('Delete'), enabled: false),
                  ],
                ),
                child: Text('Menu'),
              ),
            ),
            FrostedButton.glass(
              onPressed: () => showFrostedSnackBar(
                context,
                Text('Saved to Drafts'),
                actionLabel: Text('Undo'),
                onAction: () {},
              ),
              child: Text('Snack bar'),
            ),
          ]),
        ),
      ],
    ),
    kitSection(
      'Tooltip: rest a pointer on Share, or hold it',
      children: [
        kitRow([
          FrostedTooltip(
            message: 'Share with your team',
            child: FrostedIconButton(
              Icon(FrostedGlyphs.share),
              semanticLabel: 'Share',
              onPressed: () {},
            ),
          ),
        ]),
      ],
    ),
    kitSection('Action sheet, in place', children: [_sheet]),
    kitSection(
      'Snack bar tones, in place',
      children: const [
        FrostedSnackBar(Text('Your changes are saved')),
        FrostedSnackBar(
          Text('Check your connection and try again.'),
          title: Text('Upload paused'),
          tone: FrostedTone.warning,
        ),
        FrostedSnackBar(
          Text('The file could not be opened'),
          tone: FrostedTone.danger,
        ),
      ],
    ),
  ],
);

const _sheet = FrostedActionSheet<String>(
  title: Text('Photo'),
  message: Text('Choose what to do with this photo.'),
  actions: [
    FrostedActionSheetAction(Text('Share'), value: 'share'),
    FrostedActionSheetAction(Text('Duplicate'), value: 'duplicate'),
    FrostedActionSheetAction(
      Text('Delete'),
      value: 'delete',
      isDestructiveAction: true,
    ),
  ],
);
