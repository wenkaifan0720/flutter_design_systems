## 0.1.0

- First release: a glass surface for Flutter that bends, scatters and lights the page behind it, and the parts of a whole app on it.
- The material: `Glass`, regular and clear, light, dark or tinted, and `GlassGroup` for panes that flow together and part.
- `GlassApp`, or `GlassHost` in an app of your own, with an accent of your own (`GlassAccent`).
- Controls, bars, navigation, dialogs, menus, fields, pickers, progress, lists, tables, charts and toasts. The documentation site shows
  every part.
- Every part works with a finger, a pointer, the keyboard and a screen reader, right to left and at large text sizes, and follows Reduce
  Transparency, Increase Contrast and Reduce Motion.
- Tested on iPhone and iPad simulators and in Chrome. It also builds for Android and macOS, where it has not been tested on devices yet;
  Windows and Linux are untested. In a browser, build with `--wasm`: without it glass is a plain fill.
