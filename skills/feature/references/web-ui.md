# Web UI: what to check

Read when the feature changes what users see or touch in a browser.

- **Every theme and size:** light and dark (and any palette), phone and desktop widths, and
  sections nested inside a different theme.
- **Contrast:** text 4.5:1, borders, icons and focus rings 3:1, on every surface the element can
  sit on (card, page background, inverted areas), at rest, on hover, when pressed, when
  selected. Transparent fills change with what's behind them.
- **Every state:** empty, loading, error, disabled, invalid, selected, long text, and a value
  past its limit.
- **Keyboard and screen readers:** every control reachable by Tab and usable with Enter and
  Space, visible focus, real labels, and roles for anything that isn't a native element.
- **Touch:** tap targets at least 44px on phones; nothing that works only on hover.
- **Reused patterns:** a component's default often isn't what screens use. Search the screens
  for overrides before matching a reference.
- **Motion:** respect reduced motion.
