# Performance Tab

Tweaks to the Caelestia dashboard's Performance tab. Built to work on any machine: if something isn't available on yours, it stays hidden.

## What it changes

- **Cleaner CPU/GPU names.** Strips the junk from hardware strings, so `AMD Ryzen 7 7840HS w/ Radeon 780M Graphics` becomes `AMD Ryzen 7 7840HS` and `Intel(R) Core(TM) i7-8700 CPU @ 3.20GHz` becomes `Intel Core i7-8700`
- **Network graph scale.** Shows the graph's current max in the corner, so a spike actually tells you something
- **Time to full.** The battery card shows how long until it's charged instead of just "Charging"

More on the way, see `plan.md`.

## Install

```sh
./install.sh
```

Defaults to `~/.config/quickshell/caelestia`. Pass a path to use somewhere else:

```sh
./install.sh /path/to/caelestia
```

Then reload the shell.

The installer patches files instead of overwriting them, so it won't wipe out other changes you've made. If your files are too different for a patch to apply, it stops before changing anything. Running it twice is fine. Originals go to `.performance-tab-backup/` in your Caelestia folder.

Needs `patch` (`pacman -S patch` if you don't have it).

## Uninstall

```sh
./uninstall.sh
```

## Layout

```
patches/   changes to existing Caelestia files
files/     new files copied in as-is
```
