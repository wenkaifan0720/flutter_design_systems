// A page to photograph on Windows and Linux. PROOF names the scene and light or dark, PROOF_LOG the file it writes to.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/needs.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/slab.dart' show tintedByGlass;
import 'package:liquid_glass_design_ui/src/warm_up.dart';

// Started by a double click it draws every shader once, then the page, and writes beside itself how long each took.
final _alone = Platform.environment['PROOF'] == null,
    _asked = (Platform.environment['PROOF'] ?? 'try,light,desktop').split(','),
    _out =
        Platform.environment['PROOF_LOG'] ??
        (_alone
            ? '${File(Platform.resolvedExecutable).parent.path}/log.txt'
            : null),
    _folder = Platform.environment['PROOF_FOLDER'];

void say(String what) {
  final line =
      '${DateTime.now().millisecondsSinceEpoch} ${Platform.environment['PROOF_NAME'] ?? _asked.join(' ')}: $what\n';
  if (_out != null)
    File(_out!).writeAsStringSync(line, mode: FileMode.append, flush: true);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) =>
      say('ERROR ${details.exceptionAsString()}');
  PlatformDispatcher.instance.onError = (error, stack) {
    say('ERROR $error\n$stack');
    return true;
  };
  say(
    'platform $defaultTargetPlatform, Impeller ${ui.ImageFilter.isShaderFilterSupported}',
  );
  void needs() => say(
    'needs: dense ${SystemNeeds.instance.value.dense}, contrast ${SystemNeeds.instance.value.contrast}, '
    'Flutter says high contrast ${PlatformDispatcher.instance.accessibilityFeatures.highContrast}, '
    '${PlatformDispatcher.instance.platformBrightness}',
  );
  needs();
  SystemNeeds.instance.addListener(needs);
  AppLifecycleListener(onStateChange: (state) => say('$state'));
  unawaited(
    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
      (_) => say('first frame drawn'),
    ),
  );
  if (_folder case final folder?) GlassPrograms.folder = folder;
  final env = Platform.environment, known = <GlassProgram>{};
  GlassPrograms.asked = (p) {
    if (known.add(p)) say('asked ${p.name}');
  };
  tintedByGlass = env['PROOF_TINT'] == 'glass';
  if (env['PROOF_FIRST'] case final first?) {
    GlassPrograms.first = [
      for (final n in first.split('+')) GlassProgram.values.byName(n),
    ];
  }
  // Every frame that took long, and the first three.
  var frames = 0;
  SchedulerBinding.instance.addTimingsCallback((times) {
    for (final t in times) {
      if (frames++ < 3 || t.rasterDuration.inMilliseconds > 24) {
        say(
          'frame $frames: build ${t.buildDuration.inMilliseconds} ms, raster ${t.rasterDuration.inMilliseconds} ms, whole ${t.totalSpan.inMilliseconds} ms',
        );
      }
    }
  });
  if (_asked[0] == 'empty') {
    return runApp(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Text('No glass', style: TextStyle(fontSize: 40))),
      ),
    );
  }
  if (_asked[0] case 'plain' || 'programs' || 'shaders' || 'try') {
    runApp(const _Plain());
    if (_asked[0] == 'plain') return;
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    if (_asked[0] == 'shaders') return _shaders(int.parse(_asked[3]));
    await _programs(_alone ? 0 : int.parse(_asked.elementAtOrNull(3) ?? '0'));
    if (_asked[0] == 'programs') return;
  }
  if (env['PROOF_LOAD'] != 'no') await loadGlass();
  say('glass ready ${GlassPrograms.ready}, complete ${GlassPrograms.complete}');
  runApp(
    GlassApp(
      title: 'Proof',
      brightness: _asked[1] == 'dark' ? Brightness.dark : Brightness.light,
      home: _asked[0] == 'words'
          ? const Center(child: Text('Words alone'))
          : const Proof(),
    ),
  );
}

// Every drawing of the warm-up by itself, each waited for until it is a picture.
Future<void> _programs(int from) async {
  final dot = ui.PictureRecorder();
  ui.Canvas(dot).drawPaint(ui.Paint());
  final image = await dot.endRecording().toImage(64, 64),
      all = WarmUp.drawings(image);
  for (var i = from; i < all.length; i++) {
    final (:program, :draw, onPage: _) = all[i];
    final name = program?.name ?? 'no program of ours';
    if (program != null) await GlassPrograms.bring([program]);
    say('DRAW $i $name');
    final clock = Stopwatch()..start(), rec = ui.PictureRecorder();
    draw(ui.Canvas(rec));
    final picture = await rec.endRecording().toImage(64, 64);
    await picture.toByteData();
    say('DREW $i $name: ${clock.elapsedMilliseconds} ms');
  }
  say('READY');
}

// Each of PROOF_SHADERS drawn once, whatever it takes.
Future<void> _shaders(int from) async {
  final all = Platform.environment['PROOF_SHADERS']!.split(';'),
      dot = ui.PictureRecorder();
  ui.Canvas(dot).drawPaint(ui.Paint());
  final image = await dot.endRecording().toImage(64, 64);
  for (var i = from; i < all.length; i++) {
    final shader = (await ui.FragmentProgram.fromAsset(all[i]))
        .fragmentShader();
    try {
      for (var k = 0; k < 16; k++) {
        shader.setImageSampler(k, image);
      }
    } catch (_) {
      // That was the last one.
    }
    say('DRAW $i ${all[i]}');
    final clock = Stopwatch()..start(), rec = ui.PictureRecorder();
    ui.Canvas(rec).drawRect(
      const ui.Rect.fromLTWH(0, 0, 64, 64),
      ui.Paint()..shader = shader,
    );
    final picture = await rec.endRecording().toImage(64, 64);
    await picture.toByteData();
    say('DREW $i ${all[i]}: ${clock.elapsedMilliseconds} ms');
  }
  say('READY');
}

class _Plain extends StatelessWidget {
  const _Plain();

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/cliffs.jpg', fit: BoxFit.cover),
        ),
        Center(
          child: Text(
            _alone ? 'One moment' : 'No glass',
            style: const TextStyle(fontSize: 40),
          ),
        ),
      ],
    ),
  );
}

class Proof extends StatefulWidget {
  const Proof({super.key});

  @override
  State<Proof> createState() => _ProofState();
}

class _ProofState extends State<Proof> {
  final _menu = GlobalKey(), _photo = GlobalKey(), _save = GlobalKey();
  final _scroll = ScrollController();
  final _toggle = GlobalKey();
  bool _sheet = false, _on = true, _popover = false;
  double _amount = .6;
  int _tab = 0, _view = 1;

  String get _scene => _asked[0];

  @override
  void initState() {
    super.initState();
    unawaited(_play());
  }

  Future<void> _wait(int ms) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  // A finger that rests on it for [held].
  Future<void> _press(Offset at, Duration held) async {
    final binding = GestureBinding.instance, view = View.of(context).viewId;
    binding.handlePointerEvent(
      PointerDownEvent(position: at, pointer: 9, viewId: view),
    );
    say('down');
    await Future<void>.delayed(held);
    binding.handlePointerEvent(
      PointerUpEvent(position: at, pointer: 9, viewId: view),
    );
    say('up');
  }

  void _click(Offset at, {int buttons = kPrimaryButton}) {
    final binding = GestureBinding.instance, view = View.of(context).viewId;
    binding
      ..handlePointerEvent(
        PointerAddedEvent(
          position: at,
          kind: PointerDeviceKind.mouse,
          viewId: view,
        ),
      )
      ..handlePointerEvent(
        PointerDownEvent(
          position: at,
          kind: PointerDeviceKind.mouse,
          buttons: buttons,
          pointer: 7,
          viewId: view,
        ),
      )
      ..handlePointerEvent(
        PointerUpEvent(
          position: at,
          kind: PointerDeviceKind.mouse,
          pointer: 7,
          viewId: view,
        ),
      )
      ..handlePointerEvent(
        PointerRemovedEvent(
          position: at,
          kind: PointerDeviceKind.mouse,
          viewId: view,
        ),
      );
  }

  Offset _middle(GlobalKey key) {
    final box = key.currentContext!.findRenderObject()! as RenderBox;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  Future<void> _play() async {
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    await _wait(int.parse(Platform.environment['PROOF_AT'] ?? '2500'));
    say('now');
    say(
      'window ${MediaQuery.sizeOf(context)}, ${MediaQuery.devicePixelRatioOf(context)}x, text ${DefaultTextStyle.of(context).style.fontFamily}',
    );
    switch (_scene) {
      case 'menu':
        _click(_middle(_menu));
      case 'popover':
        setState(() => _popover = true);
      case 'switch':
        _click(_middle(_toggle));
      case 'save':
        await _press(_middle(_save), const Duration(milliseconds: 600));
      case 'context':
        _click(_middle(_photo), buttons: kSecondaryButton);
      case 'bar':
        // The title's place: the first on the bar.
        _click(const Offset(34, 15));
      case 'sheet':
        setState(() => _sheet = true);
      case 'scroll':
        final times = <FrameTiming>[];
        SchedulerBinding.instance.addTimingsCallback(times.addAll);
        await _scroll.animateTo(
          900,
          duration: const Duration(seconds: 3),
          curve: Curves.linear,
        );
        await _wait(1200);
        int middle(Duration Function(FrameTiming) of) {
          final all = [for (final t in times) of(t).inMicroseconds]..sort();
          return all.isEmpty ? -1 : all[all.length ~/ 2];
        }
        say(
          'scroll: ${times.length} frames, build ${middle((t) => t.buildDuration)} us, raster ${middle((t) => t.rasterDuration)} us',
        );
    }
    await _wait(2500);
    say('READY');
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (_scene) {
      'bar' || 'keys' => _menuBar(),
      _ => _page(),
    };
    return GlassSheet(
      open: _sheet,
      onOpenChanged: (open) => setState(() => _sheet = open),
      semanticLabel: 'A sheet',
      content: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'A walk along the cliffs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const Text(
              'Nine kilometres, half of them uphill. Bring water and something against the wind.',
            ),
            GlassButton(onPressed: () {}, child: const Text('Start')),
          ],
        ),
      ),
      child: page,
    );
  }

  List<GlassMenuItem> get _items => [
    GlassMenuItem(
      label: 'New album',
      shortcut: const SingleActivator(LogicalKeyboardKey.keyN, control: true),
      onPressed: () {},
    ),
    GlassMenuItem(
      label: 'Open …',
      shortcut: const SingleActivator(
        LogicalKeyboardKey.keyO,
        control: true,
        shift: true,
      ),
      onPressed: () {},
    ),
    GlassMenuItem(
      label: 'Rename',
      shortcut: const SingleActivator(LogicalKeyboardKey.enter, alt: true),
      onPressed: () {},
    ),
    GlassMenuItem.submenu(
      label: 'Move to',
      items: [GlassMenuItem(label: 'Holidays', onPressed: () {})],
    ),
    const GlassMenuItem.divider(),
    GlassMenuItem(label: 'Sort by name', checked: true, onPressed: () {}),
    GlassMenuItem(
      label: 'Delete',
      shortcut: const SingleActivator(LogicalKeyboardKey.delete),
      isDestructiveAction: true,
      onPressed: () {},
    ),
  ];

  Widget _menuBar() => GlassMenuBar(
    appName: 'Proof',
    menus: [
      GlassMenuItem.submenu(label: 'File', items: _items),
      GlassMenuItem.submenu(
        label: 'View',
        items: [GlassMenuItem(label: 'Grid', checked: true, onPressed: () {})],
      ),
    ],
    child: _page(),
  );

  Widget _page() => Stack(
    children: [
      Positioned.fill(
        child: ListView(
          controller: _scroll,
          padding: EdgeInsets.zero,
          children: [
            for (final name in const [
              'cliffs',
              'meadow',
              'night',
              'cliffs',
              'meadow',
            ])
              Image.asset('assets/$name.jpg', height: 380, fit: BoxFit.cover),
          ],
        ),
      ),
      Positioned(
        left: 24,
        right: 24,
        top: 48,
        child: Column(
          spacing: 20,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                GlassButton(onPressed: () {}, child: const Text('Share')),
                GlassButton(
                  onPressed: () {},
                  kind: GlassKind.clear,
                  child: const Text('Clear'),
                ),
                GlassButton(
                  key: _save,
                  onPressed: () {},
                  tint: const Color(0xFF0088FF),
                  child: const Text('Save'),
                ),
                GlassButton(onPressed: null, child: const Text('Off')),
                GlassButton.round(
                  onPressed: () {},
                  semanticLabel: 'Add',
                  icon: const Text('+'),
                ),
                GlassMenu(
                  key: _menu,
                  semanticLabel: 'Options',
                  items: _items,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    child: Text('Options'),
                  ),
                ),
              ],
            ),
            SizedBox(
              width: 320,
              child: GlassSegmentedControl<int>(
                value: _view,
                onChanged: (i) => setState(() => _view = i),
                children: const {
                  0: Text('Day'),
                  1: Text('Week'),
                  2: Text('Month'),
                },
              ),
            ),
            Row(
              spacing: 20,
              children: [
                GlassPopover(
                  open: _popover,
                  content: (context) => const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('A popover with a few words'),
                  ),
                  child: const Text('Here'),
                ),
                GlassSwitch(
                  key: _toggle,
                  value: _on,
                  onChanged: (on) => setState(() => _on = on),
                ),
                SizedBox(
                  width: 220,
                  child: GlassSlider(
                    value: _amount,
                    onChanged: (v) => setState(() => _amount = v),
                  ),
                ),
              ],
            ),
            GlassContextMenu(
              items: _items,
              child: Container(
                key: _photo,
                width: 220,
                height: 130,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Image.asset('assets/night.jpg', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(
              width: 320,
              child: Glass(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'A pane of glass with some words on it, over a photograph.',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 20,
        child: Center(
          child: SizedBox(
            width: 380,
            child: GlassTabBar(
              tabs: const [
                GlassTab(label: 'Today', icon: Text('T')),
                GlassTab(label: 'Places', icon: Text('P')),
                GlassTab(label: 'You', icon: Text('Y')),
              ],
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
              semanticLabel: 'Sections',
            ),
          ),
        ),
      ),
    ],
  );
}
