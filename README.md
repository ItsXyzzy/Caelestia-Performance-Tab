# Caelestia Performance Tab

A rework of the Performance tab in the [Caelestia](https://github.com/caelestia-dots/shell) dashboard. Same look, more useful at a glance.

It's meant to work on any machine. If your hardware doesn't report something (no battery, no temp sensor, no GPU), that part hides instead of showing a dead bar or "N/A".

![Performance tab](assets/screenshot.png)

## What's changed

**CPU & GPU cards**
- **Temperature ring.** The ring around the icon shows temperature out of 100°C instead of repeating the usage number. The ring and thermometer turn red past 90°C
- **Usage history.** The old temperature bar is now a sparkline of recent usage
- **Cleaner names.** `AMD Ryzen 7 7840HS w/ Radeon 780M Graphics` becomes `AMD Ryzen 7 7840HS`, and `Intel(R) Core(TM) i7-8700 CPU @ 3.20GHz` becomes `Intel Core i7-8700`

**Network card**
- **Graph scale.** Shows the graph's current max in the corner, so you can tell a 30 KiB/s blip from a 30 MiB/s download

**Battery card**
- **Time to full.** Shows how long until it's charged instead of just "Charging"

**Everywhere**
- **Continuous graphs.** CPU, GPU and network history keep recording in the background, so the graphs are already full when you open the tab instead of starting from empty

## Requirements

- Caelestia shell, user install at `~/.config/quickshell/caelestia` (or pass a path)
- `patch` (`pacman -S patch`)

## Install

```sh
git clone https://github.com/ItsXyzzy/Caelestia-Performance-Tab.git
cd Caelestia-Performance-Tab
./install.sh
```

Then reload the shell.

### Options

| Option | What it does |
| --- | --- |
| `--no-background` | Only record history while the Performance tab is open. Saves a little polling (and battery) when the dashboard is closed, but the graphs start empty each time |
| `path/to/caelestia` | Install somewhere other than `~/.config/quickshell/caelestia` |

```sh
./install.sh --no-background ~/my/caelestia
```

### How the installer works

It patches Caelestia's files rather than overwriting them, so any other changes you've made to those files are kept. Before touching anything it checks every patch applies. If one doesn't (your files are too different), it stops and changes nothing. Running it again is safe. Originals are backed up to `.performance-tab-backup/` in your Caelestia folder.

## Uninstall

```sh
./uninstall.sh
```

Reverts the patches and removes the added files. Pass the same path if you installed somewhere custom.

## Files touched

| File | Change |
| --- | --- |
| `modules/dashboard/Performance.qml` | patched |
| `modules/dashboard/performance/HeroCard.qml` | patched |
| `modules/dashboard/performance/NetworkCard.qml` | patched |
| `modules/dashboard/performance/BatteryTank.qml` | patched |
| `modules/dashboard/performance/names.js` | added |
| `services/UsageHistory.qml` | added |

## Known limitations

- History starts the first time you open the Performance tab after logging in, not at login
- The temperature ring uses a fixed 100°C scale
- **Updating:** run `./uninstall.sh` from your old copy before installing a newer version. A newer patch won't apply on top of an older one (the installer will refuse safely, it just won't upgrade in place yet)

## Roadmap

See [plan.md](plan.md). Next up: swap usage in the memory card, power draw and health on the battery card, and a top processes card.

## More mods

Notes tab, Weather hourly forecast and battery popout: [Caelestia-Prefs](https://github.com/ItsXyzzy/Caelestia-Prefs)
