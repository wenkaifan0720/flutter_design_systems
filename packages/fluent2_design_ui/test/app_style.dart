// One app style given through the theme (README "Make it yours"), as the
// presets sheet draws it beside the presets.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

/// One app style over [base]: choices 28 square, controls 40 tall, a 12
/// radius and a 2 px side in the brand's stroke.
Fluent2ThemeData appStyle(Fluent2ThemeData base) {
  const radius = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  final edge = BorderSide(width: 2, color: base.colors.brandStroke1);
  final control = Fluent2Style.from(
    minimumSize: const Size(0, 40),
    shape: radius,
  );
  final framed = Fluent2Style.from(
    minimumSize: const Size(0, 40),
    shape: radius,
    side: edge,
  );
  return base.copyWith(
    primaryButtonTheme: control,
    secondaryButtonTheme: framed,
    outlineButtonTheme: framed,
    checkboxTheme: Fluent2Style.from(
      fixedSize: const Size.square(28),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      side: edge,
    ),
    radioTheme: Fluent2Style.from(fixedSize: const Size.square(28), side: edge),
    switchTheme: Fluent2Style.from(fixedSize: const Size(52, 28), side: edge),
    textFieldTheme: framed,
    tagTheme: Fluent2Style.from(shape: radius, side: edge),
    tabListTheme: Fluent2Style.from(shape: radius),
    segmentedButtonTheme: framed,
    avatarTheme: Fluent2Style.from(shape: radius),
    cardTheme: Fluent2Style.from(shape: radius, side: edge),
  );
}

/// The parts an app sizes and shapes: choices, fields (one invalid),
/// buttons (one disabled), tabs, a segmented strip, tags, a slider and
/// avatars.
Widget appParts() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 12,
  children: [
    Row(
      spacing: 16,
      children: [
        Fluent2Checkbox(value: true, semanticLabel: 'On', onChanged: (_) {}),
        Fluent2Checkbox(value: false, semanticLabel: 'Off', onChanged: (_) {}),
        Fluent2Switch(value: true, semanticLabel: 'On', onChanged: (_) {}),
        Fluent2Switch(value: false, semanticLabel: 'Off', onChanged: (_) {}),
      ],
    ),
    Fluent2RadioGroup<String>(
      label: const Text('Digest'),
      value: 'daily',
      onChanged: (_) {},
      options: const [
        Fluent2Radio('daily', Text('Daily')),
        Fluent2Radio('weekly', Text('Weekly')),
      ],
    ),
    Fluent2TextField(
      semanticLabel: 'Project',
      hintText: 'Northwind launch',
      onChanged: (_) {},
    ),
    Fluent2TextField(
      semanticLabel: 'Code',
      hintText: 'Not a code',
      invalid: true,
      onChanged: (_) {},
    ),
    Row(
      spacing: 8,
      children: [
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          onPressed: () {},
          child: const Text('Save'),
        ),
        Fluent2Button(onPressed: () {}, child: const Text('Cancel')),
        const Fluent2Button(
          appearance: Fluent2ButtonAppearance.outline,
          onPressed: null,
          child: Text('Off'),
        ),
      ],
    ),
    Fluent2TabList(
      tabs: const [Text('Today'), Text('Week'), Text('Month')],
      selectedIndex: 1,
      onChanged: (_) {},
    ),
    Fluent2SegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        Fluent2ButtonSegment(0, 'List'),
        Fluent2ButtonSegment(1, 'Grid'),
        Fluent2ButtonSegment(2, 'Map'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        const Fluent2Tag(Text('Launch')),
        Fluent2InteractionTag(
          const Text('Design'),
          selected: true,
          onPressed: () {},
        ),
      ],
    ),
    Fluent2Slider(semanticLabel: 'Volume', value: 0.4, onChanged: (_) {}),
    const Row(
      spacing: 8,
      children: [
        Fluent2Avatar(name: 'Ines Duarte'),
        Fluent2Avatar(name: 'Kai Ito', shape: Fluent2AvatarShape.square),
      ],
    ),
  ],
);
