// The feedback parts: banner, skeleton, status view.
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'sheet_kit.dart';

void _none() {}

/// The feedback sheet.
class FeedbackSheet extends StatelessWidget {
  /// The sheet.
  const FeedbackSheet({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SheetSection(
        'Banner',
        children: [
          Spec(
            'Info',
            width: 150,
            PixelBanner(message: Text('A new version is ready.')),
          ),
          Spec(
            'Success, with a title',
            width: 150,
            PixelBanner(
              tone: PixelTone.success,
              title: Text('Saved'),
              message: Text('Your changes are on every device.'),
            ),
          ),
          Spec(
            'Warning, dismissible',
            width: 150,
            PixelBanner(
              tone: PixelTone.warning,
              title: Text('Offline'),
              message: Text('Changes are kept here until you are back.'),
              onDismiss: _none,
            ),
          ),
          Spec(
            'Danger, with actions',
            width: 220,
            PixelBanner(
              tone: PixelTone.danger,
              title: Text('Payment failed'),
              message: Text('The card was declined.'),
              actions: [
                PixelButton(onPressed: _none, child: Text('Retry')),
                PixelButton(onPressed: _none, child: Text('Change card')),
              ],
            ),
          ),
          Spec(
            'Narrow: actions go under',
            width: 110,
            PixelBanner(
              tone: PixelTone.danger,
              message: Text('The card was declined.'),
              actions: [PixelButton(onPressed: _none, child: Text('Retry'))],
              onDismiss: _none,
            ),
          ),
        ],
      ),
      const SheetSection(
        'Skeleton',
        children: [
          Spec('Block', PixelSkeleton(width: 60, height: 24)),
          Spec('Line', PixelSkeleton.text(width: 60)),
          Spec('Disc', PixelSkeleton.circle()),
          Spec(
            'A row to come',
            width: 120,
            Row(
              children: [
                PixelSkeleton.circle(semanticLabel: 'Loading people'),
                PixelGapX(4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PixelSkeleton.text(),
                      PixelGapY(3),
                      PixelSkeleton.text(width: 50),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SheetSection(
        'Status view',
        children: [
          Spec(
            'Empty',
            width: 150,
            PixelStatusView(
              icon: PixelIcons.tasks,
              title: Text('No tasks yet'),
              message: Text('Add one to start your day.'),
              actions: [
                PixelButton(onPressed: _none, child: Text('Add a task')),
              ],
            ),
          ),
          Spec(
            'Failed',
            width: 150,
            PixelStatusView(
              tone: PixelTone.danger,
              title: Text('Could not load'),
              message: Text('Check the connection and try again.'),
              actions: [PixelButton(onPressed: _none, child: Text('Retry'))],
            ),
          ),
          Spec(
            'Done',
            width: 120,
            PixelStatusView(
              tone: PixelTone.success,
              title: Text('All caught up'),
            ),
          ),
          Spec(
            'Compact',
            width: 110,
            PixelStatusView(
              compact: true,
              icon: PixelIcons.search,
              title: Text('No results'),
              message: Text('Try another word.'),
            ),
          ),
        ],
      ),
    ],
  );
}
