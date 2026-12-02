// A record's history down its rule, newest first, what a list says when
// it has nothing to show, and what a page says while it loads or when it
// cannot load.
import 'package:civic_ui/civic_ui.dart';

import '../kit.dart';
import '../kit_permits.dart' show PermitsSay;

Widget kitHistoryDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Timeline, empty & loading states',
  sections: [
    KitSection(
      title: 'Timeline',
      children: [
        Builder(
          builder: (context) => CivicTimeline(
            entries: [
              CivicTimelineEntry(
                title: context.say('Permit approved'),
                date: context.say('7 November 2026'),
                child: CivicLink(
                  onPressed: () {},
                  child: Text(context.say('Download your permit')),
                ),
              ),
              CivicTimelineEntry(
                title: context.say('Proof of address checked'),
                date: context.say('5 November 2026'),
                child: Text(
                  context.say(
                    'We matched your tenancy agreement to your address.',
                  ),
                ),
              ),
              CivicTimelineEntry(
                title: context.say('Application received'),
                date: context.say('3 November 2026'),
              ),
            ],
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Empty state',
      children: [
        CivicEmptyState(
          title: const Text('You have no applications yet'),
          actions: [
            CivicButton(
              onPressed: () {},
              child: const Text('Apply for a permit'),
            ),
          ],
          children: const [
            Text('When you apply for a permit, it will show here.'),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'No results',
      children: [
        CivicEmptyState(
          title: Text('No streets match "Quillon"'),
          children: [
            Text('Check the spelling, or search without the house number.'),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Loading',
      children: [CivicLoadingState(label: Text('Loading your applications'))],
    ),
    KitSection(
      title: 'Could not load',
      children: [
        CivicErrorState(
          title: const Text('Sorry, there is a problem with the service'),
          message: const Text(
            'Your applications could not be shown. Try again later.',
          ),
          onRetry: () {},
        ),
      ],
    ),
  ],
);
