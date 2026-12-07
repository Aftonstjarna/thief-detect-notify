# Detection Notification (`detect_notify.kpf`)

**Author:** Aftonstjarna

Displays a `[DETECTED]` HUD message when you are detected in a way that marks
`Detected?` as `Yes` on the end-of-mission stats screen and disqualifies the
**Ghost** achievement (with an option to flash on every new detection), plus
brief `[CAUTION]` and `[DANGER]` status change notifications when hostile
enemies start searching or engage in combat.

Reloading a save made before detection resets tracking automatically. Loading a
save where you were already detected will not false-trigger the message.

## Installation

1. Open your *Thief: The Dark Project Remastered* install folder
   (In Steam: right-click the game → **Manage** → **Browse local files**).
2. Copy `detect_notify.kpf` into the `mods/` folder.
3. Launch the game, open **Extras** → **Mods**, enable **Detection Notification**,
   and click **Apply**.
   *(Alternatively, add `kpf:/mods/detect_notify` to `mod_path` in `cam_user.cfg`.)*

## Configuration (Optional)

If you have **[Mod Configuration Menu (MCM)](https://github.com/Aftonstjarna/thief-mcm)**
installed, all settings below appear automatically under **Extras** → **Mod Config**
→ **Detection Notification** (no extra files needed).

You can also configure them manually in `cam_user.cfg` or `user.cfg` inside your
Saved Games config folder:

- **Windows:**
  ```text
  %USERPROFILE%\Saved Games\Nightdive Studios\Thief Remastered\
  ```
- **Linux / SteamOS (Proton):**
  ```text
  ~/.local/share/Steam/steamapps/compatdata/4200960/pfx/drive_c/users/steamuser/Saved Games/Nightdive Studios/Thief Remastered/
  ```

Available settings (one per line, space-separated):

| Setting | Default | Description |
|---|---|---|
| `detect_notify_duration <ms>` | `4000` (min `500`) | How long the `[DETECTED]` notification stays on screen, in milliseconds. |
| `detect_notify_show_source <0\|1>` | `0` | `0` = Shows `[DETECTED]`<br>`1` = Shows `[DETECTED] by <AI> (<id>)` when the detecting character is identified. |
| `detect_notify_repeat <0\|1>` | `0` | `0` = Notifies once per mission (or after reloading an undetected save).<br>`1` = Flashes `[DETECTED]` every time an enemy newly detects you. |
| `detect_notify_status <0\|1>` | `1` | `1` = Shows brief `[CAUTION]` / `[DANGER]` messages when detection status changes.<br>`0` = Disables status change notifications. |
| `detect_notify_status_duration <ms>` | `1500` (min `300`) | How long `[CAUTION]` and `[DANGER]` status messages stay on screen, in milliseconds. |
| `detect_notify_caution_alert_level <1\|2\|3>` | `2` | Minimum enemy threat level that triggers `[CAUTION]`: `1` = Suspicious with line of sight or searching, `2` = Actively searching with weapon raised, `3` = Max-alert searching only. |
| `detect_notify_show_alert_level <0\|1>` | `0` | `0` = Shows `[CAUTION]`<br>`1` = Appends the alert level `(N)`, e.g. `[CAUTION] (2)`. |

Example `.cfg` snippet:

```text
detect_notify_duration 4000
detect_notify_show_source 1
detect_notify_repeat 1
detect_notify_status 1
detect_notify_status_duration 1500
detect_notify_caution_alert_level 2
detect_notify_show_alert_level 1
```

## Changelog

### v1.1.0
- Added self-contained Mod Configuration Menu (MCM) registration (`mcm.rml` +
  `mcm.lua`) exposing all 7 settings in **Extras** → **Mod Config**.
- Added `detect_notify_repeat` option to flash `[DETECTED]` on every new
  detection instead of only once per mission.
- Added brief `[CAUTION]` and `[DANGER]` status change notifications
  (`detect_notify_status`, `detect_notify_status_duration`,
  `detect_notify_caution_alert_level`, `detect_notify_show_alert_level`).

### v1.0
- Initial release: on-screen `[DETECTED]` HUD notification matching the
  end-of-mission `Detected?` stat and Ghost achievement, with configurable
  duration and optional source display.

## AI Notice

This mod and its documentation were created with AI assistance; the maintainer
reviews and playtests all output.
