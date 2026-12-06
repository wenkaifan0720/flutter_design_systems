## 1.0.0

- The data a design system's app shell is drawn from (`NavTab`, `ShellAction`, `ChromeGround`,
  `ChromeGroundScope`), the preview frame (`PreviewFrame`, `PreviewFrameData`, `PreviewStage`, `PreviewDevice`,
  `PreviewPlatform` and its `PreviewPlatformDevice` extension) and `MediaSlotImage`, moved from
  `package:ui_core/host.dart` (ui_core 2.x) with their names and behaviour unchanged. Depends on Flutter alone.
- `ShellInsets` stays in ui_core, as `RawShellInsets` (ui_core 3.0.0), and `RawRoutePresentation` is ui_core's own:
  this package no longer re-exports it.
