// One app style given through the theme (README "Every part's size and
// shape"), and the parts that draw fills inside a frame of their own, as the
// presets sheet draws them.
import 'package:frosted_ui/frosted_ui.dart';

/// One app style over [base]: choices 28 square (the check cut at 8),
/// controls 40 tall, a 12 radius and a 2 px edge in the accent. The parts
/// that hold fills (groups, a list, a palette, a progress bar, a composer)
/// take the radius and the edge on their frame, a segmented strip, a split
/// button and a track the radius alone (a segmented button's side edges each
/// segment); their fills run concentric inside.
FrostedThemeData appStyle(FrostedThemeData base) {
  const radius = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  final edge = BorderSide(width: 2, color: base.colorScheme.accent);
  final control = FrostedStyle.from(
    minimumSize: const Size(0, 40),
    shape: radius,
  );
  final frame = FrostedStyle.from(shape: radius, side: edge);
  return base.copyWith(
    components: base.components.copyWith(
      checkbox: FrostedStyle.from(
        fixedSize: const Size.square(28),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        side: edge,
      ),
      radio: FrostedStyle.from(fixedSize: const Size.square(28), side: edge),
      switchTheme: FrostedStyle.from(fixedSize: const Size(52, 30)),
      button: control,
      textField: FrostedStyle.from(
        minimumSize: const Size(0, 40),
        shape: radius,
        side: edge,
      ),
      tabBar: control,
      tag: FrostedStyle.from(shape: radius, side: edge),
      segmentedButton: FrostedStyle.from(shape: radius),
      toggleGroup: frame,
      buttonGroup: frame,
      splitButton: FrostedStyle.from(shape: radius),
      command: frame,
      listSection: frame,
      progress: frame,
      meter: FrostedStyle.from(shape: radius),
      composer: frame,
    ),
  );
}

/// The parts that draw fills inside a frame: a segmented button's chosen
/// plate, a toggle group's plates, a button group's chosen item, a split
/// button's halves, a list's chosen row, a palette's lit row, a progress
/// bar's fill, a track's end bands and a composer's buttons.
Widget framedParts() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 12,
  children: [
    FrostedSegmentedButton<int>(
      label: 'Range',
      segments: const [
        FrostedButtonSegment(0, Text('Day')),
        FrostedButtonSegment(1, Text('Week')),
        FrostedButtonSegment(2, Text('Month')),
      ],
      value: 0,
      onChanged: (_) {},
    ),
    Row(
      children: [
        FrostedToggleGroup<String>(
          semanticLabel: 'Text style',
          multiSelectionEnabled: true,
          segments: const [
            FrostedButtonSegment('b', Text('Bold')),
            FrostedButtonSegment('i', Text('Italic')),
            FrostedButtonSegment('u', Text('Under')),
          ],
          selected: const {'b', 'u'},
          onSelectionChanged: (_) {},
        ),
      ],
    ),
    Row(
      spacing: 12,
      children: [
        FrostedButtonGroup(
          items: [
            FrostedButtonGroupItem(
              label: const Text('List'),
              selected: true,
              onPressed: () {},
            ),
            FrostedButtonGroupItem(label: const Text('Grid'), onPressed: () {}),
          ],
        ),
        FrostedSplitButton(
          label: const Text('Save'),
          onPressed: () {},
          actions: [
            FrostedSplitAction(label: const Text('Save as'), onPressed: () {}),
          ],
        ),
      ],
    ),
    FrostedListSection(
      rows: [
        FrostedListTile(
          title: const Text('Doors'),
          selected: true,
          onPressed: () {},
        ),
        FrostedListTile(title: const Text('Seats'), onPressed: () {}),
      ],
    ),
    const FrostedCommand(
      commands: [RawCommand(label: 'Open the report')],
      maxHeight: 120,
    ),
    const FrostedLinearProgressIndicator(
      value: .6,
      minHeight: 14,
      label: 'Uploading',
    ),
    const FrostedTrack(
      bands: [
        FrostedBand(60, name: 'Saved'),
        FrostedBand(40, variant: FrostedBandVariant.left, name: 'to go'),
      ],
    ),
    FrostedComposer(hintText: 'Message', onSend: (_) {}, onAttach: () {}),
  ],
);
