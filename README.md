# VXNQR HUB

Modular, frosted-glass Roblox script hub with a non-blocking animated loader, custom anime avatar PFP (`assets/vxnqr_pfp.png`), Lucide/custom icon resolver, and automatic per-game routing.

## Structure

- `loader.luau` — Single entry point. Cleans previous instances, plays the animated **VXNQR HUB** boot card, detects `PlaceId` / `GameId`, and downloads/launches only the matching module.
- `core/ui.luau` — Clean Maclib UI adapter (`biggaboy212/Maclib`) with responsive sizing, step-snapped sliders, live status telemetry, subtle dark acrylic tints, and a draggable PFP reopen pill.
- `core/icons.luau` — Resolves crisp bespoke `128x128` PNG tab icons (`assets/icons/*.png`), `assets/vxnqr_pfp.png`, and verified Roblox fallback assets.
- `core/intro.luau` — Animated splash screen with glowing PFP ring, progress bar, and visible retry/error card.
- `core/registry.luau` — Maps `PlaceId` / `GameId` to dedicated game scripts, with automatic fallback to `universal/universal.luau`.
- `games/snipe_for_animals.luau` — Dedicated module for **Snipe For Animals** (`PlaceId: 134649509355224`).
- `universal/universal.luau` — Universal fallback hub (Player ESP, FOV, Fullbright, Potato FPS, WalkSpeed, JumpPower, Fly, Noclip, Ctrl+Click TP, Spectate/TP, Anti-Staff, Lowest-Player Server Hop, Configs).

## GitHub Deployment (Phase 1 Keyless)

1. Push the contents of this `vxnqr-hub/` folder to your GitHub repository.
2. Open `loader.luau` — `CONFIG.RepoBase` is already pointed at `https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main` (edit if you fork or rename).
3. Run or share the single loadstring:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main/loader.luau"))()
```

## Local Executor Testing (Before Pushing to GitHub)

Copy the `vxnqr-hub/` folder into your executor's `workspace/vxnqr-hub/` directory and execute `loader.luau`. `loader.luau` automatically prefers local `vxnqr-hub/` files when present.
