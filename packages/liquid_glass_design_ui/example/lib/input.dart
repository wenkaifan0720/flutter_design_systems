import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// What the parts below are shown as: the device decides how they look at rest.
enum ShownAs {
  here('This device', null),
  touch('iPhone, iPad', TargetPlatform.iOS),
  desktop('Mac', TargetPlatform.macOS);

  const ShownAs(this.label, this.platform);

  final String label;

  /// Null for what the page round it is shown as.
  final TargetPlatform? platform;
}

/// What a part was last used with: it decides, press by press, how the part answers.
enum UsedWith {
  finger('Finger'),
  mouse('Mouse or trackpad'),
  pencil('Pencil'),
  keys('Keyboard');

  const UsedWith(this.label);

  final String label;
}

/// The same few parts as an iPad or a Mac has them, to be tried with a finger, a mouse and the keyboard, and what they were last used with.
class InputTrial extends StatefulWidget {
  const InputTrial({
    super.key,
    required this.brightness,
    required this.kind,
    required this.icon,
    this.photo,
  });

  final Brightness brightness;
  final GlassKind kind;

  /// The round button's icon.
  final Widget icon;

  /// What lies under the parts that are glass; the card itself when null.
  final ImageProvider? photo;

  @override
  State<InputTrial> createState() => _InputTrialState();
}

class _InputTrialState extends State<InputTrial> {
  // Has the keyboard itself once a part is pressed, so that Tab goes on from here and not from the top of the page.
  final _parts = FocusNode(debugLabel: 'The parts to try', skipTraversal: true);
  ShownAs _as = ShownAs.here;
  UsedWith? _with;
  bool _on = true;
  double _level = .4, _count = 2;
  int _day = 0;
  String _place = 'Kyoto';

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    _parts.dispose();
    super.dispose();
  }

  void _use(UsedWith by) {
    if (mounted && by != _with) setState(() => _with = by);
  }

  // After the key has done its work, so that Tab counts for the part it comes to.
  bool _key(KeyEvent event) {
    if (event is KeyDownEvent) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _parts.hasFocus) _use(UsedWith.keys);
      });
      SchedulerBinding.instance.ensureVisualUpdate();
    }
    return false;
  }

  void _down(PointerDownEvent event) {
    if (!_parts.hasFocus) _parts.requestFocus();
    _use(switch (event.kind) {
      PointerDeviceKind.touch => UsedWith.finger,
      PointerDeviceKind.stylus ||
      PointerDeviceKind.invertedStylus => UsedWith.pencil,
      _ => UsedWith.mouse,
    });
  }

  Widget _row(List<Widget> parts) => Wrap(
    spacing: 22,
    runSpacing: 18,
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: parts,
  );

  @override
  Widget build(BuildContext context) {
    final b = widget.brightness, k = widget.kind, photo = widget.photo;
    final platform = _as.platform ?? RawPlatformScope.of(context);
    final glass = _row([
      GlassButton(
        onPressed: () {},
        kind: k,
        brightness: b,
        child: const Text('Directions'),
      ),
      GlassButton(
        onPressed: () {},
        kind: k,
        brightness: b,
        tint: const Color(0xFF0A7AFF),
        child: const Text('Start'),
      ),
      GlassButton.round(
        onPressed: () {},
        kind: k,
        brightness: b,
        semanticLabel: 'Like',
        icon: widget.icon,
      ),
      SizedBox(
        width: 220,
        child: GlassSearchField(kind: k, brightness: b),
      ),
    ]);
    final plain = _row([
      GlassSegmentedControl<int>(
        value: _day,
        onChanged: (day) => setState(() => _day = day),
        brightness: b,
        semanticLabel: 'Period',
        children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
      ),
      GlassSwitch(
        value: _on,
        onChanged: (on) => setState(() => _on = on),
        brightness: b,
        semanticLabel: 'Offline maps',
      ),
      SizedBox(
        width: 180,
        child: GlassSlider(
          value: _level,
          onChanged: (level) => setState(() => _level = level),
          brightness: b,
          semanticLabel: 'Volume',
        ),
      ),
      GlassStepper(
        value: _count,
        min: 0,
        max: 9,
        onChanged: (count) => setState(() => _count = count),
        brightness: b,
        semanticLabel: 'People',
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          // The picker says the word itself.
          const ExcludeSemantics(child: Text('Place')),
          Flexible(
            child: GlassMenuPicker<String>(
              value: _place,
              options: const ['Kyoto', 'Lisbon', 'Lofoten'],
              onChanged: (place) => setState(() => _place = place),
              brightness: b,
              semanticLabel: 'Place',
            ),
          ),
        ],
      ),
      GlassContextMenu(
        brightness: b,
        semanticLabel: 'Trail',
        items: [
          GlassMenuItem(label: 'Rename', onSelected: () {}),
          GlassMenuItem(label: 'Duplicate', onSelected: () {}),
        ],
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x1F808080),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text('Hold, or right-click'),
          ),
        ),
      ),
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        Center(
          child: GlassSegmentedControl<ShownAs>(
            value: _as,
            onChanged: (as) {
              setState(() => _as = as);
              _parts.requestFocus();
            },
            brightness: b,
            semanticLabel: 'Shown as',
            children: {for (final as in ShownAs.values) as: Text(as.label)},
          ),
        ),
        Listener(
          onPointerDown: _down,
          child: Focus(
            focusNode: _parts,
            includeSemantics: false,
            child: RawPlatformScope(
              platform: platform,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 22,
                children: [
                  if (photo == null)
                    glass
                  else
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: photo,
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(26),
                          child: glass,
                        ),
                      ),
                    ),
                  plain,
                ],
              ),
            ),
          ),
        ),
        Semantics(
          liveRegion: true,
          child: Text.rich(
            TextSpan(
              children: [
                if (_with case final by?)
                  TextSpan(
                    text: '${by.label}. ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                TextSpan(text: _what(platform, _with)),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

// What to look for, by the device shown and what it was last used with.
String _what(TargetPlatform platform, UsedWith? by) {
  final desktop = switch (platform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => true,
    _ => false,
  };
  return switch (by) {
    null => 'Try the parts with a finger, a mouse and the Tab key.',
    UsedWith.finger || UsedWith.pencil => 'Glass grows and lights up where it is pressed, and leans after the finger.',
    UsedWith.keys => 'A ring stands round the part that has the keyboard; Space presses it, the arrows change it.',
    UsedWith.mouse when desktop => 'Glass greys a little under the pointer. Pressed, it grows a little at once and keeps its shape.',
    UsedWith.mouse => 'A mouse is taken as a finger. Nothing marks a part before it is pressed.',
  };
}
