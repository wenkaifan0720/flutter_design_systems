## 0.1.0

- First release: a Flutter implementation of IBM's Carbon Design System v11, not made or endorsed by IBM.
- Carbon's White, Gray 10, Gray 90 and Gray 100 themes (`CarbonThemeData.white()`, `.g10()`, `.g90()`, `.g100()`),
  with Carbon's colour tokens under their Carbon names on `CarbonColors` and Carbon's layering model
  (`CarbonLayer`, `layerAt`, `fieldAt`, `borderSubtleAt`). White by day and Gray 100 by night by default.
- IBM Plex Sans, Mono, Sans Arabic and Sans JP bundled, with Carbon's productive type tokens on `CarbonTextTheme`.
- Carbon's icons (@carbon/icons) as `CarbonIcons`, drawn by `CarbonIcon` at Carbon's sizes.
- Carbon's spacing scale (`CarbonSpacing`), component sizes, focus border (keyboard only, text fields always) and
  productive motion.
- Components with Carbon's anatomy, sizes and states, from buttons, fields, checkboxes, toggles, tabs, tags and the
  content switcher to modals, notifications, the UI shell, the data table, pagination, the progress indicator and
  charts on Carbon's categorical palette; phone parts drawn from Carbon's tokens.
- No tap floor beyond Carbon's own sizes; an app raises its targets with ui_core's `RawTapTargetScope`.
