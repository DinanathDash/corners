# Corners

Corners rounds the bottom of your Mac's screen to mirror the hardware-curved top corners of modern Apple displays, bringing the symmetrical aesthetic of the latest PROLED MacBook Pro displays to any Mac.

A Droplet for [Droppy](https://getdroppy.app), built with [DroppyKit](https://getdroppy.app/docs/droppykit).

## What it does

- **Mirrors top display corners.** Puts clean, smooth rounded corners at the bottom of the screen to give your MacBook or external display balanced, symmetrical bezels.
- **Apple continuous squircle curvature.** Emulates Apple's native continuous superellipse (G2 curvature / ~60% corner smoothing), alongside a classic circular arc mode.
- **Micro corner overlays.** Renders only at the screen corners with zero CPU overhead, zero extra compositing latency, and no ProMotion 120Hz frame drops.
- **Mouse passthrough.** Completely non-interactive and transparent to clicks, drags, full-screen apps, and Dock interactions.
- **Shelf widget.** Live shelf widget with play/pause wash button styling, dimmed state when paused, solo and paired layouts (with paired header hiding), and a right-click menu for Pause/Resume, Presets, and Settings.
- **Command Center tiles.** Quick Rounded corners toggle tile (with compact notch support and detail popover) and Corner radius slider tile.
- **Thunderstorm integration.** Search and control Corners from `/corners` with live inspector preview and actions for toggling, presets, curve style, placement, and display targets.
- **Island notification pill.** Transient island pill showing active/paused state and current radius when toggling rounded corners.
- **Droppy shortcuts integration.** Direct keyboard shortcut support managed through Droppy's native Shortcuts settings with live chord readout.
- **Localized.** Translated across all 28 languages supported by Droppy.

## How to use it

1. Activate Corners in Droppy.
2. In Settings, select your desired corner radius or choose a preset like **MacBook Pro Liquid Retina** or **MacBook Pro PROLED XDR**.
3. Choose whether to round bottom corners only or all four corners, and whether to apply to the built-in screen, external monitors, or all displays.
4. Toggle corners or adjust radius anytime via the shelf widget, Command Center, Thunderstorm (`/corners`), or your configured keyboard shortcut.

## Settings

- **Rounded corners:** Turns corner rounding on or off.
- **Keyboard shortcut:** Configurable global shortcut configured on Droppy's Shortcuts page.
- **Preset:** Hardware-matched curves for popular Apple displays (MacBook Pro Liquid Retina, MacBook Pro PROLED XDR, MacBook Air, Subtle, Deep CRT).
- **Corner radius:** Adjusts the radius from 4 pt to 40 pt (default: 18 pt).
- **Curve style:** Switches between Continuous (squircle) (Apple G2 style) and Circular (classic CRT style).
- **Corners to round:** Choose between *Bottom only* (ideal for MacBooks with notched displays) and *All four corners* (for external monitors).
- **Active displays:** Select *Built-in display*, *External displays*, or *All displays*.
- **Lock screen and screen saver:** Explains macOS system security isolation inside loginwindow preventing overlay windows above secure login surfaces.

## Privacy

Corners requires no special permissions, captures no screen content, intercepts no keyboard or mouse events, and sends no data off your Mac. All settings are stored locally in Droppy's droplet preferences.

## Credits

- App icon designed by [@tixtixtixtix](https://github.com/tixtixtixtix).

## License

MIT. See [LICENSE](LICENSE).
