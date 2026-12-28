# Count badge in Adobe Spectrum

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/spectrum.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/spectrum.md) for a figure that matters by itself.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read messages

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 8),
        SpectrumNotificationBadge(
          count: unread,
          semanticLabel: '$unread unread',
        ),
        const SizedBox(height: 12),
        SpectrumButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The number to show. Null shows a dot.
- `child`: The widget the badge sits on, at its top corner.
- `size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `semanticLabel`: What a screen reader says for the badge.

API: [SpectrumNotificationBadge](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumNotificationBadge-class.html)

## Parameters of SpectrumBadge

- `child`: The word, usually a `Text`.
- `tone`: What kind of message it is: neutral, informative, positive, notice or negative.
- `fillStyle`: Filled, pale, or with an outline.
- `icon`: An icon before the word.

API: [SpectrumBadge](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
