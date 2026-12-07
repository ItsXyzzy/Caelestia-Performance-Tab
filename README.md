# Caelestia Performance Tab

A rework of the Performance tab in the [Caelestia](https://github.com/caelestia-dots/shell) dashboard.
It's meant to work on any machine. If your hardware doesn't report something (no battery, no temp sensor, no GPU), that part hides instead of showing a dead bar or "N/A". I've only tested on my laptop running CachyOS

![Performance tab 1](assets/screenshot1.png)
![Performance tab 2](assets/screenshot2.png)

## What's changed

**Processes**
- **Top processes.** An Overview/Processes toggle above the CPU/GPU cards swaps them for your top 5 processes, sorted by CPU or memory.
- **End a process.** Click the × next to one of your own processes, then the ✓ to confirm. Sends a normal terminate signal, so apps can close cleanly.

**CPU & GPU cards**
- **Temperature ring.** The ring around the icon shows temperature out of 100°C instead of the usage number. The ring and thermometer turn red past 90°C
- **Usage history.** The old temperature bar is now a sparkline of recent usage
- **Cleaner names.** `AMD Ryzen 7 7840HS w/ Radeon 780M Graphics` becomes `AMD Ryzen 7 7840HS`, and `Intel(R) Core(TM) i7-8700 CPU @ 3.20GHz` becomes `Intel Core i7-8700`

**Network card**
- **Graph scale.** Shows the graph's current max in the corner.

**Memory card**
- **Swap usage.** Shows swap used/total under the gauge. Hidden if you have no swap.

**Battery card**
- **Time to full.** Shows how long until it's charged.
- **Power draw.** Current watts in or out.
- **Battery health.** Capacity compared to when it was new, if your battery reports it.

**Everywhere**
- **Continuous graphs.** CPU, GPU and network history keep recording in the background, so the graphs are already full when you open the tab.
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

```sh
caelestia shell -k
caelestia shell
```

### Options

| Option | What it does |
| --- | --- |
| `--no-background` | Only record history while the Performance tab is open. Saves a little polling (and battery) when the dashboard is closed, but the graphs start empty each time |
| `--no-processes` | Hide the Overview/Processes toggle and the process list |
| `path/to/caelestia` | Install somewhere other than `~/.config/quickshell/caelestia` |

```sh
./install.sh --no-background ~/my/caelestia
```

### How the installer works

It patches Caelestia's files rather than overwriting them, so any other changes you've made to those files are kept. Before touching anything it checks every patch applies. If one doesn't (your files are too different), it stops and changes nothing. Running it again is safe. Originals are backed up to `.performance-tab-backup/` in your Caelestia folder.

## Updating

```sh
git pull
./install.sh
```

The installer recognises older versions of this mod, removes them and installs the new one. Pass the same options and path you used the first time.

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
| `modules/dashboard/performance/MemoryCard.qml` | patched |
| `modules/dashboard/performance/names.js` | added |
| `modules/dashboard/performance/ProcessCard.qml` | added |
| `services/UsageHistory.qml` | added |
| `services/SwapUsage.qml` | added |
| `services/ProcessList.qml` | added |

## Known limitations

- History starts the first time you open the Performance tab after logging in, not at login
- Process CPU is a share of the whole CPU (like the CPU card), so it reads lower than per-core tools like btop
