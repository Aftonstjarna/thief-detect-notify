# Detection Notification (`detect_notify.kpf`)

**Author:** Aftonstjarna

Displays a `[DETECTED]` HUD message the moment you are detected in a way that
marks `Detected?` as `Yes` on the end-of-mission stats screen and disqualifies
the **Ghost** achievement.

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

You can customize the notification by adding these lines to `cam_user.cfg` or
`user.cfg` in your Saved Games config folder:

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
| `detect_notify_duration <ms>` | `4000` (min `500`) | How long the notification stays on screen, in milliseconds. |
| `detect_notify_show_source <0\|1>` | `0` | `0` = Shows `[DETECTED]`<br>`1` = Shows `[DETECTED] by <AI> (<id>)` when the detecting character is identified. |

Example `.cfg` snippet:

```text
detect_notify_duration 5000
detect_notify_show_source 1
```

## Changelog

### v1.0
- Initial release: on-screen `[DETECTED]` HUD notification matching the
  end-of-mission `Detected?` stat and Ghost achievement, with configurable
  duration and optional source display.

## AI Notice

This mod and its documentation were created with AI assistance.
