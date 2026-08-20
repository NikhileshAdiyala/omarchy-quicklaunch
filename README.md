# Quick Launch

A 4-slot quick-launcher for the [Omarchy](https://omarchy.org/) shell bar.
Put the apps you use every day one click away.

![Quick Launch in the bar](preview.png)

*(shown with all four slots empty — the default first-run state)*

## Requirements

- Omarchy 4.0 ("quattro") or newer, with the Quickshell-based `omarchy-shell`.

## Install

```bash
omarchy plugin add https://github.com/hotshotpotluckydragon/omarchy-quicklaunch.git --enable
```

That clones this repo into `~/.config/omarchy/plugins/hotshotpotluckydragon.quicklaunch/`
and adds it to your bar. If you'd rather do it by hand:

```bash
git clone https://github.com/hotshotpotluckydragon/omarchy-quicklaunch.git \
  ~/.config/omarchy/plugins/hotshotpotluckydragon.quicklaunch
omarchy plugin enable hotshotpotluckydragon.quicklaunch left
```

(`left`/`center`/`right` picks which bar section it lands in — see
`omarchy plugin enable --help`.)

To remove it later:

```bash
omarchy plugin disable hotshotpotluckydragon.quicklaunch
```

## Use

- **Empty slot** → click (or right-click) it, search your installed apps, pick one.
- **Filled slot** → click to launch it.
- **Right-click** a filled slot to swap it for a different app.
- **Middle-click** a filled slot to clear it.

No config file to hand-edit required — everything above is done from the bar.

## Configuration

The four assigned apps are stored as desktop-entry ids on this widget's own
`shell.json` layout entry (the same mechanism the built-in system tray uses
for its pinned icons):

```json
{ "id": "hotshotpotluckydragon.quicklaunch", "apps": ["firefox", "org.gnome.Nautilus", "", ""] }
```

You're welcome to edit that entry directly in `~/.config/omarchy/shell.json`
instead of using the picker — it hot-reloads on save, and both routes write
to the same place.

## How it's built

- `manifest.json` — plugin metadata (id, entry point, bar-widget placement).
- `BarWidget.qml` — the widget: four icon slots plus a searchable app picker,
  built on the shell's own `qs.Ui` components (`PopupCard`, `TextField`,
  `BarWidget`) and its shared `appLibrary` service, so icons, names, and
  launch behavior match the rest of the system.
- `Model.js` — small pure functions for the 4-slot array (pad/truncate/set),
  covered by `tests/model.test.js`.

## Develop / test

```bash
npm test
```

Only `Model.js` is plain JS and unit-testable outside Quickshell; the QML
itself is best checked live (`omarchy plugin validate .`, then reload the
shell and watch it run).

## License

MIT — see [LICENSE](LICENSE).
