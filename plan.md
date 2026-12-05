# Performance Tab Mod: Plan

Rework of the dashboard Performance tab. It has to work on any machine (desktop or laptop, AMD/NVIDIA/Intel, with or without swap, PPD, etc.). Nothing tuned to one specific PC.

## Ground rules

- **Degrade gracefully.** If a metric isn't available, hide it and reflow. Never show "N/A", a dead bar or a zero that's really "unknown".
- **Follow upstream patterns** so it ports cleanly to the plugin system later:
  - Every card sits in a `WrappedLoader`
  - Services are refCounted and pulled in with `ServiceRef` so polling only runs while something is using them
  - All user-facing strings go through `Tr.tr()`
  - Sizes and spacing come from `Tokens`, colours from `Colours.palette`
- **Any new card must be added to the placeholder `active` condition** in `Performance.qml`, or "No widgets enabled" breaks.
- Prefer existing data sources (UPower, the `Gpu`/`Cpu` services) over raw sysfs reads.
- Don't touch the C++ plugin. Everything has to ship as QML.
- No unnecessary or AI-sounding comments in the code.

## What the code tells us (Phase 0 done)

**Hard constraint:** `Cpu`, `Gpu`, `Memory`, `Storage`, `Config` and `Tokens` live in the compiled C++ plugin (`Caelestia.Services` / `Caelestia.Config`). A mod can't change them without users rebuilding the plugin. So:
- We can't add new `Config.dashboard.performance.showX` keys. New toggles go through the installer (baked in) or our own small JSON read with `FileView`
- Missing data (swap, GPU memory, process list) needs our own QML singletons (`FileView` on `/proc`, `Timer`, a plain `refCount`). `ServiceRef` only accepts C++ services, so our singletons get ref-counted by hand (`Component.onCompleted` / `onDestruction`)
- The sparkline needs `CircularBuffer` from the root `Caelestia` module, not `Caelestia.Internal`. Import it qualified to avoid picking the wrong one
- `NetworkUsage` is a C++ service. `services/NetworkUsage.qml` is a leftover upstream doesn't use
- Bugs inside those services get reported upstream, not patched

**Useful finds:**
- `CircularBuffer` (from `Caelestia.Internal`) and `SparklineItem` (from `Caelestia.Components`) are usable from QML. CPU/GPU sparklines are cheap: push `Cpu.percentage` into a buffer on a timer and hand it to `SparklineItem`
- Power profiles are already in the bar's battery popout (with degradation warnings). **Phase 5 dropped**, it'd be a duplicate
- Battery card is already hidden on desktops, GPU card already hides when no GPU is found, every card already has a toggle
- The network graph already has separate down/up lines and auto-scales. The "half-drawn" graph in the screenshot is just the 30-sample history still filling up, not a layout bug
- `HeroCard`: the ring around the icon is **usage**, the same number as the cookie. The two-segment bar is **temperature / 100°C** (M3 progress bar with a stop dot), hardcoded to 100°C and not labelled
- `StorageCard`'s dropdown shows `modelData.mount`, but on my machine that comes out as `nvme0n1`, so the C++ `Storage` service is filling `mount` with a device name (or grouping by disk). Upstream issue

## Done

- [x] `performance/names.js`: display-only cleanup of CPU/GPU names, applied in `Performance.qml`. Tested against Ryzen mobile/desktop, Intel Core/Ultra/Celeron, NVIDIA and Radeon strings
- [x] Network graph: scale label (current max) in the top left once data comes in
- [x] Battery: shows time to full while charging, falls back to "Charging" when UPower doesn't know yet
- [x] Originals backed up to `perf-mod-backups/`
- [x] HeroCard: icon ring shows temperature (fixed 100°C max, red past 90°C), temp bar replaced with a usage sparkline, temp hides when there's no sensor
- [x] `services/UsageHistory.qml`: singleton that keeps CPU/GPU history and holds refs to Cpu, Gpu and NetworkUsage so graphs stay continuous. Respects each card's show toggle. `--no-background` installer flag turns it off
- [x] Installer moved to `~/Github/performance-tab`, patch-based, tested install/reinstall/uninstall

## Phase 1: Fix what's there

### 1.1 HeroCard
- [x] Done (see above)
- [ ] Test on a machine with no temp sensor to confirm the C++ service gives NaN or 0 there

### 1.2 Storage
- [ ] Report the `mount` label issue upstream with a screenshot
- [ ] Read/write throughput: own small QML service on `/proc/diskstats`, only if it fits without cramming the card

### 1.3 One gauge language
- [ ] Decide after 1.1, since the HeroCard change already shifts the balance
- [ ] Memory and storage both use the 270° arc, so it's really HeroCard that's the odd one out

## Phase 2: Battery card

- [ ] Power draw in watts (`changeRate`), health % (`healthPercentage` if `healthSupported`). Verify against the Quickshell UPower docs
- [ ] Any new line has to go in the `Contents` component, since it's drawn twice (normal and clipped inside the fill) for the colour inversion effect
- [ ] Icon is always `battery_full`. Could follow the level

## Phase 3: Small additions

### 3.1 Swap in the memory card
- [ ] Own QML service reading `SwapTotal` / `SwapFree` from `/proc/meminfo`
- [ ] Hidden when SwapTotal is 0

### 3.2 Sparklines on CPU/GPU
- [x] Done

## Phase 4: Top processes card (new)

- [ ] Own QML service. `ps %cpu` is a lifetime average and useless here: compute deltas from `/proc/[pid]/stat` between polls, or take the second iteration of `top -b -n 2 -d 1`
- [ ] Top 5, CPU/RAM sort toggle, only polls while visible
- [ ] Click to kill with a confirm. SIGTERM only, not for other users' processes
- [ ] Toggle via installer (see hard constraint), and it must be added to the placeholder condition
- [ ] Placement needs a mock first

## Phase 5: Power profile switcher
Dropped, it's already in the battery popout.

## Phase 6: GPU memory and power

- [ ] Can't extend the C++ `Gpu` service, so this needs its own QML service and per-vendor code. Biggest effort for the smallest payoff on the list. Do it last, or not at all

## Open questions

1. Is Phase 6 worth doing at all? If yes, which GPU vendors?
2. Where does the processes card go? A third row in the main column, or does it replace something? Needs a layout mock before building
3. ~~Toggles~~: decided, installer flags
4. ~~Temp max~~: decided, fixed 100°C
5. Changes to upstream files vs new files: how much can be done as new files so the installer (and later the plugin) stays clean?

## Test matrix

Run through all of these before release:

- [ ] Laptop, AMD iGPU, on battery and charging
- [ ] Desktop, no battery (battery card gone, layout reflows)
- [ ] NVIDIA dGPU
- [ ] No GPU detected (GPU card hidden)
- [ ] No swap
- [ ] No temperature sensors
- [ ] Every card disabled (placeholder shows)
- [ ] Only one card enabled (still looks right on its own)
- [ ] Dashboard closed: confirm polling actually stops

## Out of scope

- NPU usage (nothing exposes it cleanly on Linux)
- Fan RPM (too inconsistent across vendors)
- Turning the tab into btop. It's a glance surface: anything detailed goes behind a collapsible card, same as the hourly weather

## Shipping

- [ ] Installer option per new feature, same style as the existing mods
- [ ] New strings wrapped in `Tr.tr()`
- [ ] Code cleaned up before release (no unnecessary comments)
- [ ] Plan for the plugin migration: keep new logic in new files where possible
