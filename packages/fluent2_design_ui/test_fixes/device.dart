// 5.14.0: Fluent2Flavor is Fluent2Device and flavor is device; dart fix renames them (device.dart.expect).
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

const Fluent2Flavor windows = Fluent2Flavor.windows;

Widget app(RouterConfig<Object> router) => Fluent2App(
  flavor: Fluent2Flavor.windows,
  home: Fluent2App.router(flavor: windows, routerConfig: router),
);

Widget host(Widget child) =>
    Fluent2Host(flavor: Fluent2Flavor.web, child: child);

Fluent2ThemeData theme() => Fluent2ThemeData.from(
  brand: const Color(0xFF107C10),
  flavor: Fluent2Flavor.web,
).copyWith(flavor: Fluent2Flavor.windows);

bool onWindows(Fluent2ThemeData theme) => theme.flavor == Fluent2Flavor.windows;

List<Fluent2Flavor?> read(Fluent2App app, Fluent2Host host) => [
  app.flavor,
  host.flavor,
];
