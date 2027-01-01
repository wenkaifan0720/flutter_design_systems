// AntCorners.fullMaxRadius is the most a round end reaches: a round button's, a
// circle button's and a badge's. A person's picture and a switch stay as they are.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/round_ends.dart';

void _tap() {}

Widget _app(double? most, Widget home) {
  final theme = AntThemeData.light(device: AntDevice.desktop);
  final corners = AntCorners(xs: 0, sm: 0, base: 0, lg: 0, fullMaxRadius: most);
  return AntApp(
    key: UniqueKey(),
    theme: theme.copyWith(
      desktop: theme.desktop.copyWith(corners: corners),
      mobile: theme.mobile.copyWith(corners: corners),
    ),
    home: Align(alignment: Alignment.topLeft, child: home),
  );
}

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a round button': () => const AntButton(
        shape: AntButtonShape.round,
        onPressed: _tap,
        child: Text('Send'),
      ),
      'a circle button': () => const AntButton(
        shape: AntButtonShape.circle,
        onPressed: _tap,
        child: Text('A'),
      ),
      'a badge': () => const AntBadge(count: 12, semanticLabel: '12 unread'),
    },
    always: {
      'a switch': () =>
          AntSwitch(semanticLabel: 'Reminders', value: true, onChanged: (_) {}),
      "a person's picture": () =>
          const AntAvatar(initials: 'AR', semanticLabel: 'Ana Ruiz'),
    },
  );
}
