# BloxFruits Script

Ultra-lightweight, zero-lag, **modular** Blox Fruits script engineered purely for Roblox Luau executors—with strictly 9 requested features, no third-party UI libraries, no `GetDescendants()` in loops, and a single priority Finite State Machine.

---

## One-Line Executor Usage

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/yunuse1919-source/BloxFruitSScript/main/loader.lua?t=" .. tostring(os.time())))()
```

---

## Repository Structure

```text
loader.lua              -- Entry point, BF_REQUIRE, BF_CLEANUP, Anti-AFK
core/
  config.lua            -- Settings, feature toggles, safe limits
  adapter.lua           -- Throttled CommF_ / Net wrapper, Sea detection, Portal helper
  cache.lua             -- Event-driven EntityCache (Enemies, SeaBeasts, Boats, Fruits, Berries, CharParts)
  movement.lua          -- Single Heartbeat flight + Noclip + Boat steering helper
  combat.lua            -- Safe Fast Attack (0.12-0.16s jitter), Auto Buso, Auto Equip, Safe Bring Mob
  scheduler.lua         -- Single Priority FSM loop
data/
  quests.lua            -- Sea 1, Sea 2, and Sea 3 Level-to-Quest tables
modules/
  world.lua             -- 1) Fruit Sniper, 2) Auto Grab Fruit (+ Auto Store), 3) Berry Farm
  raid.lua              -- 4) Auto Raid (Island 1 -> 5), 5) Auto Buy Raid Chip
  farm.lua              -- 6) Auto Level Farm, 7) Auto Elite Hunter, 8) Auto Mob/Boss Farm
  sea.lua               -- 9) Auto Sea Event (SeaBeast, Shark, Piranha, Terrorshark, Ship, HauntedShip)
ui/
  menu.lua              -- Ultra-lightweight native ScreenGui (gethui -> CoreGui -> PlayerGui)
README.md               -- Setup guide & loadstring snippet
```

---

## Strictly 9 Features & FSM Priorities

| # | Feature | Priority | Behavior |
|---|---------|:---:|---|
| 1 | **Fruit Sniper** | Background | Non-blocking fruit spawn detector & alert feed |
| 2 | **Auto Grab Fruit** | 1 | Flies to dropped fruits (prioritizing sniped fruits) + optional Auto Store |
| 3 | **Auto Raid** | 2 | Island 1 -> 5 raid progression loop |
| 4 | **Auto Buy Raid Chip** | 2 (Companion) | Buys selectable raid chip before entering raid |
| 5 | **Auto Elite Hunter** | 3 | Hunts spawned Elite Pirates (`Diablo`, `Deandre`, `Urban`) |
| 6 | **Auto Sea Event** | 4 | Engages `SeaBeast`, `Shark`, `Piranha`, `Terrorshark`, `Ship`, `HauntedShip` |
| 7 | **Berry Farm** | 5 | Collects berry bushes with respawn cooldown tracking |
| 8 | **Auto Mob/Boss Farm** | 6 | Live selectable mob/boss list from `Cache.Enemies` |
| 9 | **Auto Level Farm** | 7 | Quest-based level farming across Sea 1, Sea 2, and Sea 3 |

---

## Core Engineering Guarantees

- **Zero `script.Parent` / Studio `require`**: All modules load via `getgenv().BF_REQUIRE(path)` with `?t=os.time()` cache-busting.
- **Zero `GetDescendants()` in Loops**: `core/cache.lua` maintains entity sets via `ChildAdded`, `ChildRemoved`, `CollectionService`, and `CharacterAdded`.
- **Single Priority FSM**: `core/scheduler.lua` preempts lower-priority tasks cleanly so features never fight over `HumanoidRootPart.CFrame`.
- **Anti-Rubberband Flight**: Single `RunService.Heartbeat` linear flight clamped to `260-295` studs/sec, zeroing linear/angular velocities and applying portal shortcuts in Sea 2/3 when closer than flying.
- **Remote Throttling & Safe Combat**: Minimum `0.45s` cooldown per `CommF_` bucket; `0.12s-0.16s` jittered attack loop; ownership-checked `isnetworkowner()` Bring Mob within `250` studs.
- **Clean Re-Execute**: `getgenv().BF_CLEANUP()` disconnects every `RBXScriptConnection`, cancels spawned threads, restores `Set3dRenderingEnabled(true)`, and destroys old GUI instances.
