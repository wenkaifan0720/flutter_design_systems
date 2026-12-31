# Light

## `AuroraEffects`

The settings of the light: how bright it is, how far it reaches, how it moves.

`AuroraEffects(…)`

- `double? light`: How bright the light is: 1 by default, 0 for none.
- `double? reach`: How far the light of a hovered or working component reaches in from the edge: 1 is up to 28 pixels, 0 only the edge.
- `double? rise`: How high the light rises from the edge, as a factor: 1 by default, 0 for only the bright line.
- `double? falloff`: How fast the light gets weaker away from the edge: 2 by default, 1 for a wide soft light, 4 for a narrow one.
- `double? drift`: How fast the colours of something that is running move; 0 for not at all.
- `double? curtain`: How high the curtain of light on a running `AuroraCard` is, as a factor: 1 by default, 0 for none.

Has to be true: `light == null || light >= 0`; `reach == null || reach >= 0`; `rise == null || rise >= 0`; `falloff == null || falloff > 0`; `drift == null || drift >= 0`; `curtain == null || curtain >= 0`.

## `AuroraLights`

The colours of the light. Six sets come with the package.

`AuroraLights(…)`

- `required Color amber`: One of the eight colours.
- `required Color rose`: One of the eight colours.
- `required Color magenta`: One of the eight colours.
- `required Color violet`: One of the eight colours.
- `required Color blue`: One of the eight colours.
- `required Color sky`: One of the eight colours.
- `required Color teal`: One of the eight colours.
- `required Color green`: One of the eight colours.

`AuroraLights.from(…)`: The eight colours from `colors`, which repeat if there are fewer. Also takes `List<Color> colors`. Without `amber`, `rose`, `magenta`, `violet`, `blue`, `sky`, `teal`, `green`. Has to be true: `colors.isNotEmpty`.

## `AuroraSurface`

A box with light at its edge, for a component of your own.

`AuroraSurface(…)`

- `required AuroraFace face`: How it looks.
- `Set<WidgetState> states = const <WidgetState>{}`: Its states: hovered and pressed light its edge, and focused shows the line of the keyboard focus.
- `AuroraEffects? effects`: The settings of the light; null takes the theme's.
- `bool busy = false`: Whether it is working: light then runs around its edge.
- `bool running = false`: Whether it stands for something that is running, such as a timer: its colours then move slowly.
- `ValueListenable<Offset?>? caret`: Where a text caret is, from an `AuroraCaret`: the light is then below it.
- `double? seed`: A number that decides where the colours are along the edge; null takes it from the place on the page.
- `Animation<double>? opacity`: The opacity of the box and its light, but not of `child`.
- `EdgeInsets overhang = EdgeInsets.zero`: How far the box is drawn beyond `child`, such as past the edge of the screen.
- `Widget? child`: What is on it.

## `AuroraIcon`

An icon.

`AuroraIcon(icon, …)`

- `AuroraIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double weight = 1.6`: How thick its lines are, for an icon 24 wide.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in Northern Lights.

## Its pieces

`AuroraFace(…)`: How an `AuroraSurface` looks: its background, its outline, its corners and its light.

- `required Color fill`: The background colour.
- `double hairline = 0.055`: How much the outline differs from `fill`: it is lighter in dark mode and darker in light mode.
- `double radius = 19`: The radius of the corners, at most half of the shorter side.
- `double opacity = 1`: The opacity of the whole surface.
- `AuroraFlare? flare`: The light at one edge; null for none.
- `double reach = 1`: How much of the edge is lit while it is hovered or pressed: 1 as for a button, 0 for nothing.
- `double open = 0`: How much of the whole edge is always lit, from 0 to 1.
- `double line = 0`: How strong the line of the keyboard focus is, from 0 to 1.
- `double lift = 0`: How large its shadow is, for a surface above the page, such as a menu.
- `AuroraLights? lights`: Its colours; null takes the theme's.
- `Color? edge`: The colour of the outline while it isn't lit, such as red for an error; null draws the `hairline`.
- `bool bare = false`: Whether the light is drawn without the background, as for a link.
- `BorderSide? rim`: A border in place of the `hairline`; an `edge` sets its colour.
- `List<BoxShadow>? shadows`: The shadows, in place of the one from `lift`.

`AuroraIconData(path, …)`: An icon of Northern Lights, made of lines in a box of 24 by 24.

- `String path`: The path, as in the `d` of an SVG path.
- `bool directional = false`: Whether it is mirrored where the text runs from right to left.
- `bool filled = false`: Whether it is filled, and not only an outline.
