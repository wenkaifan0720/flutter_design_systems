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

- `count`: The number; null shows a dot.
- `child`: The widget below the badge; null shows only the badge.
- `size`: The size of the button that it belongs to.
- `semanticLabel`: The name for a screen reader; the number when null.

API: [SpectrumNotificationBadge](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumNotificationBadge-class.html)

## Parameters of SpectrumBadge

- `child`: The label.
- `tone`: The status, which sets the colour.
- `fillStyle`: How it shows its colour.
- `icon`: An icon before the label.

API: [SpectrumBadge](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
