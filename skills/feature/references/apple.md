# iOS and other Apple apps: what to check

Read when the feature changes a Swift or SwiftUI app or package.

- **Logic apart from UI:** rules and state live in plain Swift that tests can run without a
  simulator; views only display and forward actions.
- **Lifecycle:** backgrounding, being killed and relaunched, and restoring where the user was.
  Saved data survives app updates and old saved formats still load.
- **Every device and setting:** small and large phones, iPad if supported, portrait and
  landscape, light and dark, Dynamic Type at its largest sizes, and right-to-left if localized.
- **Accessibility:** VoiceOver labels and order, controls at least 44pt, and Reduce Motion.
- **Input:** taps, drags that are cancelled halfway, and double taps; undo where the action
  changes state.
- **Offline and permissions:** no network, and a permission the user declined.
- **Performance:** no work on the main thread that can stall a frame.
