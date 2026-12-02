/// Fluent 2's MessageBar: its four intents, a title before the body,
/// actions after it (laid on one line while they fit and under the body
/// when not), dismissible, the square cut for an edge, and a bar that
/// goes when dismissed.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

Widget kitMessageBarDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Message bar',
  sections: [
    kitSection('Intents', children: [kitSpecimenMessageBarIntents()]),
    kitSection('With actions', children: [kitSpecimenMessageBarActions()]),
    kitSection(
      'Multiline',
      children: [
        Fluent2MessageBar(
          title: Text('Storage almost full'),
          body: Text(
            'Northwind has used 9.4 GB of its 10 GB. Uploads will pause '
            'when the space runs out; archive old files or add storage.',
          ),
          intent: Fluent2MessageIntent.warning,
          layout: Fluent2MessageLayout.multiline,
          actions: [
            Fluent2Button(
              size: Fluent2ButtonSize.small,
              onPressed: () {},
              child: Text('Add storage'),
            ),
            Fluent2Button(
              size: Fluent2ButtonSize.small,
              appearance: Fluent2ButtonAppearance.subtle,
              onPressed: () {},
              child: Text('Review files'),
            ),
          ],
          onDismiss: () {},
        ),
      ],
    ),
    kitSection('Square, at an edge', children: [kitSpecimenMessageBarSquare()]),
    kitSection('Dismissible', children: [const _Dismissible()]),
  ],
);

/// The four intents, each with a title.
Widget kitSpecimenMessageBarIntents() => const Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.s,
  children: [
    Fluent2MessageBar(
      title: Text('Sync paused'),
      body: Text('Files will sync again when you reconnect.'),
    ),
    Fluent2MessageBar(
      title: Text('Shared'),
      body: Text('Launch plan.docx is now shared with Design.'),
      intent: Fluent2MessageIntent.success,
    ),
    Fluent2MessageBar(
      title: Text('Due today'),
      body: Text('Review the Q4 deck before 5 PM.'),
      intent: Fluent2MessageIntent.warning,
    ),
    Fluent2MessageBar(
      title: Text('Upload failed'),
      body: Text('Budget.xlsx is larger than 250 MB.'),
      intent: Fluent2MessageIntent.error,
    ),
  ],
);

/// An invitation with its actions and a dismiss.
Widget kitSpecimenMessageBarActions() => Fluent2MessageBar(
  body: Text('Priya Raman invited you to the Design channel.'),
  actions: [
    Fluent2Button(
      size: Fluent2ButtonSize.small,
      onPressed: () {},
      child: Text('Join'),
    ),
    Fluent2Button(
      size: Fluent2ButtonSize.small,
      appearance: Fluent2ButtonAppearance.subtle,
      onPressed: () {},
      child: Text('Not now'),
    ),
  ],
  onDismiss: () {},
);

/// The square cut a page sets across its top edge.
Widget kitSpecimenMessageBarSquare() => Fluent2MessageBar(
  body: Text('You are viewing an older version of Launch plan.docx.'),
  square: true,
  icon: Fluent2Icon(Fluent2Icons.history),
  actions: [
    Fluent2Button(
      size: Fluent2ButtonSize.small,
      onPressed: () {},
      child: Text('Restore'),
    ),
  ],
);

class _Dismissible extends StatefulWidget {
  const _Dismissible();

  @override
  State<_Dismissible> createState() => _DismissibleState();
}

class _DismissibleState extends State<_Dismissible> {
  bool _shown = true;

  @override
  Widget build(BuildContext context) => _shown
      ? Fluent2MessageBar(
          body: Text('Tomas Lindqvist left a comment on your file.'),
          intent: Fluent2MessageIntent.info,
          onDismiss: () => setState(() => _shown = false),
        )
      : Align(
          alignment: AlignmentDirectional.centerStart,
          child: Fluent2Button(
            appearance: Fluent2ButtonAppearance.subtle,
            onPressed: () => setState(() => _shown = true),
            child: Text('Show again'),
          ),
        );
}
