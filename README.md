# Freecam System for Roblox

A free, drop-in freecam for Roblox experiences. Toggle it, fly the camera around with WASD and the mouse, and the HUD hides so you get a clean view.

## Install

1. In Roblox Studio, open the **Explorer**.
2. Create a **LocalScript** inside `StarterPlayer > StarterPlayerScripts`.
3. Paste the contents of [`src/Freecam.client.lua`](src/Freecam.client.lua) into it.
4. Press Play.

## Controls

| Key | Action |
| --- | --- |
| `P` | Toggle freecam |
| `W` `A` `S` `D` | Move |
| Mouse | Look around |
| `Space` / `E` | Fly up |
| `Ctrl` / `Q` | Fly down |
| `LeftShift` | Boost |
| `LeftAlt` | Slow |
| Scroll wheel | Zoom in / out |

While freecam is on, your character stops responding to movement input and the HUD is hidden. Turning it off restores both.

## Settings

Edit the values at the top of the script:

| Setting | Default | What it does |
| --- | --- | --- |
| `TOGGLE_KEY` | `P` | Key that toggles freecam |
| `MOVE_SPEED` | `30` | Studs per second |
| `BOOST_MULT` | `3` | Speed multiplier while holding Shift |
| `SLOW_MULT` | `0.25` | Speed multiplier while holding Alt |
| `ZOOM_STEP` | `0.12` | Zoom amount per scroll tick |
| `MIN_FOV` / `MAX_FOV` | `5` / `120` | Zoom limits (field of view) |
| `MOUSE_SENS` | `0.003` | Mouse look sensitivity |
| `SMOOTH` | `15` | Movement smoothing (higher is snappier) |
| `HIDE_UI` | `true` | Hide ScreenGuis and chat while active |

## License

MIT. See [LICENSE](LICENSE).
