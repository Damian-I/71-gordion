# Quickshell

## Top Bar

- [ ] Dashboard Tab
  - [ ] Overview
    - [x] Right click workspaces to open overview
    - [ ] Online calendar sync
  - [ ] Media Tab
    - [ ] Show all active media players
- [ ] Audio
  - [x] Audio device monitoring
  - [x] Audio device visibility settings (hide/unhide)
- [ ] Network
- [ ] Nightlight
- [ ] Power
- [ ] Updates
  - [x] System update checking
- [x] OBS recording/streaming status indicator

## Notifications

- [x] Add visual progress timer
  - [x] Pause visual progress timer on hover
- [ ] Auto-dismiss after configurable timeout
- [ ] Per-notification priority (low / normal / urgent)
  - [ ] Urgent notification animation (pulse / glow)
- [ ] Add image support
  - [ ] App icon image
  - [ ] Inline images (e.g. screenshots)
- [ ] App-specific accent colors
- [ ] Compact vs expanded notification layout
- [ ] Action buttons (Reply, Open, Dismiss)
  - [x] Swipe / drag to dismiss / press x
  - [ ] Expand / collapse long notifications
  - [ ] Sticky (pinned) notifications
  - [ ] Group notifications by app
- [ ] Sounds
- [x] Add Silent / DND mode
- [ ] Time-based DND schedules
- [ ] Per-app notification rules
  - [ ] Mute app
  - [ ] Always silent
  - [ ] Always urgent
- [x] Create notification center to view all notifications
  - [ ] Filter by app / time / priority
  - [x] Search notifications
  - [x] Mark as read / unread
  - [x] Notification history limit
  - [x] Add "Clear recent" button
  - [x] Add "Clear notifications older than X time" button
  - [ ] Keyboard navigation
- [x] Persist notifications across restarts
- [ ] Rate limiting / spam protection

## Launcher

- [x] Include scripts
- [x] Emoji picker (type `e`)
- [x] Web search (type `web`)
- [x] Math Calculator (type `=`)
- [x] Grid and List Layout toggles
- [ ] Search files
  - [ ] Screenshots
- [x] Emoji search and management
- [x] Unicode emoji data updates
- [ ] Cheatsheet

## Clipboard

- [x] Text & Image clipboard history support
- [x] Smart screenshot detection (auto-save recent shots)
  - [ ] Screenshot folder and `shot-` / `satty-` prefixes are hardcoded in `qs-tools`; keep in sync with the screenshot tool
- [x] Pin items to protect from clearing
- [x] Clear unpinned history
- [x] Search clipboard history
- [ ] Image preview / thumbnail cache optimization
- [ ] Ignore secrets / password manager exclusion
  - [ ] Bitwarden doesn't set `x-kde-passwordManagerHint` on Linux (requested upstream), so copies made while a window matching `bitwarden` is focused are skipped; drop this if Bitwarden adds the hint
  - [ ] Browser extension copies may not be caught (depends on the popup window's class/title)
- [ ] Skip text over 256 KiB
- [ ] History length is deliberately unbounded; the whole file is re-sent to the shell on every change, so watch load time as it grows
- [ ] Re-copying text moves the existing entry to the top instead of duplicating it
- [ ] `handle-change` must not print clipboard contents (they were logged)
- [ ] Rows via `ScriptModel` (stable selection, working add/remove transitions)
- [ ] `HyprlandFocusGrab` instead of a full-screen backdrop window
- [ ] Copying an image back from history is recorded as a new entry; the watcher pause/restart (500 ms timer) works around it
  - [ ] Detect our own copy (e.g. content hash) and drop the pause
- [ ] Stored text is trimmed, so copying it back loses leading/trailing whitespace
- [ ] Hardcoded sizes in `ClipboardManager` (`80 + 80`, margins `8`, font `10`) belong in `Theme`
- [ ] Low priority: `wl-paste --watch` spawns `qs-tools` per change; event-driven, so not an idle cost

## Cheat Sheet

- [ ] Resolve bindings path from `HOME` instead of `/home/zemmy/...`
- [ ] Read bindings with `FileView` + `watchChanges` instead of spawning `cat`
- [ ] Check whether `hyprctl binds -j` exposes descriptions, to replace regex parsing of `bindings.lua`

## Theme & Wallpaper

- [x] Add a theme file(s) to not make all colour variables static
  - [ ] Choose theme colours based on:
    - [x] Background
    - [ ] User defined
- [x] Background selector
- [x] Wallpaper transitions and shuffling
- [x] Generate Discord theme from Quickshell colors

## Services & Backend

- [x] Rust-based unified backend (`qs-tools`)
- [x] System resource monitoring (CPU/RAM/Uptime daemon)
- [x] OBS recording/streaming status monitoring
  - [ ] Screensharing indicator

## Performance (idle cost)

- [ ] `LayoutService`: remove 1 s polling timer and duplicate event socket
- [ ] `AudioService` / `qs-tools audio loop`: stop polling (was ~6 process spawns every 2 s)
  - [ ] Daemon waits on `pactl subscribe` instead of sleeping 2 s; QML takes volume/mute from daemon state
  - [ ] Control commands are queued (fast scrolling dropped steps)
  - [ ] Daemon still shells out to `pactl`; `libpulse-binding` would remove the child processes
  - [ ] Check `Quickshell.Services.Pipewire` volume scale matches `wpctl` before considering it for the main volume
- [ ] Clocks: use `SystemClock` instead of 1 s `Timer` (`DateTime.qml`, `DashOverview.qml`)
- [ ] `PowerService` countdown: compare against a deadline instead of decrementing a counter
- [ ] `PowerMenuItem`: replace 16 ms hold `Timer` with an animation
- [ ] `LyricsService` / `DashMedia`: one shared playback-position interpolator
- [ ] `MonitorService`: avoid spawning `qs-tools monitors list` on every Hyprland monitor event
  - [ ] Verify the `monitorscheme` raw event name is real
- [ ] `shell.qml`: monitor-change bounce of bar/wallpaper windows
  - [ ] Try removing it; otherwise key it on the screen's own geometry
- [ ] Measure idle RSS with/without lazy tools before retrying `LazyLoader`
  - [ ] Lazy colour picker showed a white frame (capture started before the window was mapped); needs a first-frame signal

## Architecture (project rules)

- [ ] Processes spawned from UI-module files: `WindowProvider`, `ScreenshotConfig`, `Theme.qml`, `ColorPicker`, `Screenshot`
  - [ ] `ScreenshotConfig` / `Theme.qml`: `FileView` + `JsonAdapter`
  - [ ] `WindowProvider`: try Hyprland toplevel data instead of a process
- [ ] Split `Screenshot.qml` into a service (state, save/copy/stitch, notifications) and UI
- [ ] Share capture logic between colour picker and screenshot (`ScreenCapture` in `qs.common`)
  - [ ] Capture settle delay uses a repeating `Timer`; look for a signal-based alternative
- [ ] Fold `overview/` (own `Appearance`, `Config`, `HyprlandData`) into `theme/` and `services/`
- [ ] Hardcoded colours outside `Theme`: `ColorPopover`, `SettingsPanel`, `AnnotationLayer`, `NightlightPanel`, `DashMonitors`, `Overview.qml`
- [ ] Singletons are `Item`s; use `Singleton`/`QtObject`
- [ ] Comment sweep: remove banner (`// ──── … ────`) and what-comments

# Hyprland

## Keybinds

- [ ] `Super+L` should run `qs ipc call layout toggle` instead of `qs-tools layout toggle` (the shell no longer polls for layout changes)
- [ ] `vars.lua` wraps shell IPC in `sh -c "quickshell ipc call ..."`; use `qs ipc call ...` like the other binds, if `exec_cmd` doesn't need the wrapper
- [ ] Every bind needs a `--Desc:` comment or the cheat sheet skips it; audit `bindings.lua`
- [ ] Check whether `hyprctl binds -j` exposes descriptions (see Cheat Sheet)
