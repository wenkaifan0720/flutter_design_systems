import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/service.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/task_form.dart';
part 'src/fields.dart';
part 'src/timesheet.dart';
part 'src/report.dart';

/// Opens the Fieldwork Studio service in Civic's bundled typefaces.
Future<Widget> openStintCivic(StintLaunch launch) async {
  await civicLoadFonts();
  return StintCivic(launch: launch);
}

class StintCivic extends StatefulWidget {
  const StintCivic({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintCivic> createState() => _StintCivicState();
}

class _StintCivicState extends State<StintCivic> {
  late final service = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final home = GlobalKey<_ServiceState>();
  @override
  void dispose() {
    service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: service.settings,
    builder: (_, _) {
      final p = service.settings;
      CivicThemeData themed(Brightness brightness) =>
          siteTheme(p.preset, p.accent, brightness);
      return CivicApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (p.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: p.language.locale,
        supportedLocales: StintLanguage.locales,

        home: _Service(key: home, controller: service),
        builder: (ctx, child) => StintTapTargets(
          settings: p,
          child: MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: p.scale == null
                  ? MediaQuery.textScalerOf(ctx)
                  : TextScaler.linear(p.scale!),
            ),
            child: RawCommandShortcut(
              onOpen: () => home.currentState?.commands(),
              child: CallbackShortcuts(
                bindings: {
                  for (final mac in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: mac,
                      control: !mac,
                    ): () =>
                        home.currentState?.save(),
                },
                child: child!,
              ),
            ),
          ),
        ),
      );
    },
  );
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
