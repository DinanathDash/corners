# Changelog

## [1.1.0] - 2026-12-29

- Updated to DroppyKit `1.36.0` and Droppy `17.0.0` (weak-linked).
- Added Command Center quick tiles: a Rounded corners toggle tile (with compact notch support and detail popover) and a Corner radius slider tile.
- Added Thunderstorm launcher commands, `/corners` slash scope, preset/style/placement/display search with live inspector preview, and Cmd+K actions.
- Replaced Settings menu pickers with Droppy's native Liquid Menu picker rows, removed bordered button overrides and deprecated row icons, added Settings Search anchors, and updated shortcut label refresh.
- Updated the shelf widget to hide its header when paired (`hidesHeaderWhenPaired`), pass explicit layout metrics, and provide a right-click context menu for Pause/Resume, Presets, and Settings.
- Switched the toggle HUD to Droppy's actionless Island Notification Pill so the trailing radius/status text displays cleanly without extra action-card width.
- Added full localization (`Localizable.xcstrings`) across all 28 languages supported by Droppy.

## [1.0.0] - 2026-11-28

- Added lightweight rounded corner overlays to mirror the top corners of modern MacBook displays.
- Added continuous G2 squircle curvature matching Apple Silicon and PROLED hardware bezels, alongside classic circular arcs.
- Added custom corner radius adjustments from 4 pt to 40 pt with presets for MacBook Pro Liquid Retina, MacBook Pro PROLED XDR, MacBook Air, Subtle, and Deep CRT.
- Added display targeting options for built-in, external, or all connected displays.
- Added shelf widget with reactive play/pause wash circle button and dimmed text when paused.
- Added island notification HUD with leading art preview, trailing status indicator, and quick actions ("Pause / Resume" and "Settings").
- Added keyboard shortcut integration using Droppy's native Shortcuts page.
- Added proper memory management, clean window teardown, and display parameter lifecycle handling.
