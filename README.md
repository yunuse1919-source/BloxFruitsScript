# 🍊 BloxFruits Script

Ultra-lightweight, zero-lag, **modular** Blox Fruits script with 9 carefully engineered features.  
No heavy UI libraries. No `GetDescendants()` in loops. Single Priority FSM. Anti-flag movement.

---

## ⚡ One-Line Executor Usage

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USER/BloxFruitsScript/main/loader.lua"))()
```

> **Replace** `YOUR_USER` with your GitHub username after pushing this repository.

---

## 🗂️ Repository Structure

```
loader.lua              Entry point (loadstring target)
core/
  config.lua            All settings, toggles, safe limits
  adapter.lua           Throttled CommF_ wrapper (≥0.45 s cooldown per call)
  cache.lua             Event-driven entity caches (no loop scanning)
  movement.lua          Single Heartbeat flight controller + Noclip
  combat.lua            Safe Fast Attack, Auto Buso, Bring Mob
  scheduler.lua         Single Priority FSM dispatcher
data/
  quests.lua            Complete Sea 1/2/3 level→quest tables
modules/
  world.lua             Fruit Sniper · Auto Grab Fruit · Berry Farm
  raid.lua              Auto Raid (Island 1-5) · Auto Buy Chip
  farm.lua              Auto Level Farm · Auto Elite Hunter · Auto Mob/Boss Farm
  sea.lua               Auto Sea Event (SeaBeast, Shark, Piranha, Terrorshark, Ship, HauntedShip)
ui/
  menu.lua              Native ScreenGui — zero third-party dependencies
README.md
```

---

## ✅ Features (9 Total)

| # | Feature | FSM Priority | Description |
|---|---------|:---:|---|
| 1 | **Fruit Sniper** | Background | Monitors dropped fruits; notifies & auto-flies to whitelisted rare fruits |
| 2 | **Auto Grab Fruit** | 1 (highest) | Flies to nearest dropped fruit; optionally auto-stores afterward |
| 3 | **Berry Farm** | 5 | Collects berry bushes with 60-second respawn awareness |
| 4 | **Auto Raid** | 2 | Full Island 1→5 progression loop; auto-detects exit and restarts |
| 5 | **Auto Buy Chip** | 2 (companion) | Flies to raid NPC and purchases the selected chip before entering |
| 6 | **Auto Level Farm** | 7 | Quest-based mob farming; auto accept/abandon with timeout guard |
| 7 | **Auto Elite Hunter** | 3 | Targets configured elite boss; respawn-waits and re-engages |
| 8 | **Auto Mob/Boss Farm** | 6 | Live-selectable mob name; bring-mob + fast attack loop |
| 9 | **Auto Sea Event** | 4 | Attacks SeaBeast / Shark / Piranha / Terrorshark / Ship / HauntedShip |

---

## ⚙️ Core Engineering Guarantees

### Zero-Lag Entity Cache
- `cache.lua` uses `ChildAdded` / `ChildRemoved` events — **never** `GetDescendants()` in a loop
- `CharParts` cached once on `CharacterAdded`; noclip applied to this pre-built array only

### Anti-Rubberband Flight
- Single `RunService.Heartbeat` linear interpolator in `movement.lua`
- Speed clamped to **260–295 studs/sec** (configurable, enforced at all times)
- `AssemblyLinearVelocity` and `AssemblyAngularVelocity` zeroed every frame during flight
- Portal (`CommF_:InvokeServer("requestEntrance", Vector3)`) used automatically for distances > 1500 studs in Sea 2/3

### Remote Rate Limiting
- Every `CommF_` call in `adapter.lua` enforces a **global 0.45 s floor** between any two server calls
- Per-action buckets on top (e.g., Buso = 5 s, Store = 2 s, Quest = 1.5 s)
- Fast-attack has its own 0.08 s bucket with 0.12–0.16 s jitter per hit

### Safe Bring Mob
- Only pulls mobs within 250 studs
- `pcall`-guarded `GetNetworkOwner()` check before pulling
- Disables mob collision + freezes `WalkSpeed = 0` cleanly

### Anti-Flag FSM
- **One** scheduler owns all locomotion; features never fight over `HumanoidRootPart.CFrame`
- Fruit Sniper runs as a background service, never blocking the main priority queue

### Clean Re-Execute
```lua
-- In your executor console:
getgenv().BF_CLEANUP()
-- Then re-execute loader normally
```
- Disconnects all `RBXScriptConnection`s
- Cancels all `task.spawn` threads
- Destroys old GUI
- Restores 3D rendering settings

### Anti-AFK
- `LocalPlayer.Idled` → `VirtualUser:Button2Down/Up` automatically

---

## 🎮 UI Controls

| Action | How |
|--------|-----|
| **Toggle menu** | `RightShift` |
| **Drag menu** | Click & drag the title bar |
| **Close menu** | ✕ button (menu still active in background) |
| **Enable feature** | Click the **ON/OFF** toggle |
| **Select mob target** | Type in "Target Name" box in the Farm tab |
| **Elite Hunter target** | Dropdown in Farm tab |
| **Sea event target** | Dropdown in Sea tab |
| **Weapon type** | Dropdown in Settings tab |
| **Flight speed** | Text field in Settings tab (clamped 260–295) |
| **Fruit sniper list** | Comma-separated names in Fruit tab |

---

## 🛠️ GitHub Setup & Push

```bash
cd /path/to/BloxFruitsScript
git init
git add .
git commit -m "Initial release"
git remote add origin https://github.com/YOUR_USER/BloxFruitsScript.git
git push -u origin main
```

After pushing, update **`RAW_BASE`** at the top of `loader.lua`:
```lua
local RAW_BASE = "https://raw.githubusercontent.com/YOUR_USER/BloxFruitsScript/main/"
```

Then use the final one-liner:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USER/BloxFruitsScript/main/loader.lua"))()
```

---

## 🌊 Sea Detection

| Place ID | Sea |
|----------|-----|
| `2753915549` | Sea 1 (First Sea) |
| `4442272183` | Sea 2 (Second Sea) |
| `7449423635` | Sea 3 (Third Sea) |

Detected automatically on load; quest table, portal threshold, and feature behaviour adapt accordingly.

---

## ⚠️ Disclaimer

This script is for **educational and personal use only**. Use of automation scripts in Roblox may violate the [Roblox Terms of Service](https://en.help.roblox.com/hc/en-us/articles/115004647846). The authors are not responsible for any account actions taken by Roblox as a result of using this script.
