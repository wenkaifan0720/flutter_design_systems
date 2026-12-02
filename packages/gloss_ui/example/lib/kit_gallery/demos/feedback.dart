/// Gloss's feedback: banners in local gels, the page states, the spinner
/// and progress bars filling with jade gel.
library;

import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The feedback page.
Widget kitFeedbackDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Feedback',
  sections: [
    KitSection(
      title: 'Banners',
      note: 'One tone each: smoke, jade, amber, ruby.',
      children: [
        const _Narrow(
          GlossBanner(
            title: Text('Sync is paused'),
            message: Text('Changes stay on this device until you are online.'),
          ),
        ),
        const _Narrow(
          GlossBanner(title: Text('Plan saved'), tone: GlossBannerTone.success),
        ),
        _Narrow(
          GlossBanner(
            title: const Text('Two recipes use the same pan'),
            message: const Text(
              'Thursday has the risotto and the curry at 18:30.',
            ),
            tone: GlossBannerTone.warning,
            actions: [
              GlossButton.text(child: const Text('Move one'), onPressed: () {}),
            ],
          ),
        ),
        _Narrow(
          GlossBanner(
            title: const Text('The week did not sync'),
            tone: GlossBannerTone.danger,
            actions: [
              GlossButton(child: const Text('Try again'), onPressed: () {}),
            ],
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Page states',
      children: [
        Wrap(
          spacing: GlossSpacing.large,
          runSpacing: GlossSpacing.large,
          children: [
            SizedBox(
              width: 300,
              child: GlossStateView(
                state: GlossState.empty,
                title: const Text('Nothing planned yet'),
                message: const Text('Drag a recipe onto a day.'),
                actions: [
                  GlossButton.filled(
                    child: const Text('Find recipes'),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 300,
              child: GlossStateView(
                state: GlossState.error,
                title: const Text('The week did not load'),
                icon: const Icon(LucideIcons.cloudOff),
                actions: [
                  GlossButton(child: const Text('Try again'), onPressed: () {}),
                ],
              ),
            ),
            const SizedBox(
              width: 300,
              child: GlossStateView(
                state: GlossState.loading,
                title: Text('Loading the week'),
              ),
            ),
            const SizedBox(
              width: 300,
              child: GlossStateView(
                state: GlossState.success,
                title: Text('All bought'),
              ),
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Progress',
      children: [
        KitRow(
          children: [
            GlossSpinner(semanticLabel: 'Loading'),
            GlossSpinner(size: 36, semanticLabel: 'Loading'),
          ],
        ),
        _Narrow(GlossProgressBar(value: 0.35, semanticLabel: 'Upload')),
        _Narrow(GlossProgressBar(value: 0.8, semanticLabel: 'Sync')),
        _Narrow(GlossProgressBar(semanticLabel: 'Under way')),
      ],
    ),
  ],
);

class _Narrow extends StatelessWidget {
  const _Narrow(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: child,
  );
}
