# Cortex Gunsmith

**[Download the latest release](https://github.com/IEver3st/cortex-gunsmith/releases/latest)** · [Product Page](https://gsdmods.com/scripts/cortex-gunsmith?utm_source=github&utm_medium=readme&utm_campaign=cortex-gunsmith) · [All Cortex scripts](https://gsdmods.com/scripts?utm_source=github&utm_medium=readme&utm_campaign=cortex-gunsmith) · [Docs](https://gsdmods.com/docs?utm_source=github&utm_medium=readme&utm_campaign=cortex-gunsmith) · [Discord](https://discord.com/invite/gsdmods)

> **Free download.** Get the versioned ZIP from [GitHub Releases](https://github.com/IEver3st/cortex-gunsmith/releases/latest). The archive includes the compiled interface. No checkout, Asset Escrow or web build is required.

Press **F9** to open Spotlight on a supported GTA model. Drag to rotate, scroll to zoom and hover a pin to see its current selection. Press **Tab** for the full list, including appearance options. **V** opens Looks where available. **P** hides the interface for a screenshot. Press P again or Esc to return.

You can save up to eight looks per model in the local FiveM browser profile. Select a saved look or paste its code to preview it before applying. Codes carry cosmetic choices only. They grant no items. The server checks each edit separately. If a later edit fails, earlier edits and their fees remain. Clearing the browser profile can erase local looks, so copy the codes you want to keep.

## Requirements

- [Cortex Lib](https://github.com/IEver3st/cortex-lib/releases/latest) 3.4.0 or newer (free)
- OneSync
- Qbox with ox_inventory, or standalone with no inventory. For Qbox without ox_inventory, explicitly select `Config.inventory = 'standalone'` to run free of item requirements.
- Experimental: QBCore and ESX (see Items).

## Install

1. Extract the ZIP into your FiveM resources directory. Keep the folder named `cortex-gunsmith` with `fxmanifest.lua` directly inside. Start it after Cortex Lib, the inventory you use and any game packs. This example uses ox_inventory. Omit that line on standalone servers.

   ```cfg
   ensure cortex-lib
   ensure ox_inventory
   ensure cortex-gunsmith
   ```

2. Parts are attachment items (see Items). Fitting one takes it from the player's inventory and taking it off gives it back. Standalone servers need no items: every part is free.

3. Restart the server after adding items. Run `gunsmith_check` in the server console to see the selected adapter, imported models and any missing item names. Standalone mode has no item registry.

## Items

The bench uses ox_inventory's attachment item names: `at_flashlight`, `at_grip`, `at_barrel`, `at_compensator`, `at_suppressor_light`, `at_suppressor_heavy`, the `at_muzzle_*` brakes, the `at_scope_*` sights, the `at_clip_extended_*` and `at_clip_drum_*` magazines and the `at_skin_*` finishes. ox_inventory ships 61 of the 76. The other 15 are the Mk II rounds (`at_ammo_fmj`, `at_ammo_tracer`, `at_ammo_incendiary`, `at_ammo_hollowpoint`, `at_ammo_armorpiercing`, `at_ammo_explosive`) and nine weapon kits. To use them on ox_inventory, paste `install/ox_inventory.lua` into the `Components` table of `ox_inventory/data/weapons.lua`.

The bench lists every part the game has for the weapon. A part whose item the player doesn't carry shows as not carried and can't be fitted.

If your server calls an item something else, map it:

```lua
Config.items = { at_flashlight = 'weapon_flashlight' }
```

- **ox_inventory**: fitted parts live in the weapon's `components` metadata, so ox_inventory puts them on the weapon whenever it is drawn. The tint goes in `tint` and the camo colour in `gunsmithLivery`.
- **QBCore** (qb-core inventory): parts are stored as `info.attachments` on the weapon item, the format qb-weapons reads, plus `info.tint`. Add the `at_*` items to `qb-core/shared/items.lua`, or map QBCore's own attachment names with `Config.items`.
- **ESX** (without ox_inventory): parts are loadout components and the items come from the ESX inventory. ESX can't store a camo colour, so that slot isn't offered.

QBCore and ESX support is experimental. It follows their documented APIs but hasn't been run on a live QBCore or ESX server yet, so report anything that looks wrong.

### Using an item

With `Config.openOnUse = true`, using a part item while holding a weapon opens the bench on that part's slot. On QBCore and ESX this is registered for every part item automatically. ox_inventory fits component items itself when they are used. To open the bench instead, give the item `server = { export = 'cortex-gunsmith.useItem' }`.

## Use

| Action | Keyboard and mouse | Controller |
| --- | --- | --- |
| Open / close the bench | F9, or `/gunsmith` | Bind under Settings > Key Bindings > FiveM |
| Toggle the parts list | Tab | Cycle slots with LB / RB |
| Saved looks and share codes | V | Keyboard and mouse |
| Photo mode | P, Esc to return | Keyboard and mouse |
| Turn the weapon | Drag (let go mid-drag to fling it) | Right stick |
| Zoom (in on the open part) | Mouse wheel | LT / RT |
| Pick a slot | 1 to 9, click a slot or its keycap | LB / RB, D-pad left / right |
| Browse parts | W / S, arrows, hover | D-pad up / down |
| Fit or take off | Enter, Space or click | A |
| Strip down | X | X |
| Fire a blank | F | Y |
| See it stock (hold) | C | Left stick click |
| Reset the view | R | Right stick click |
| Back / close | Esc or Backspace | B |

The blank is for show: nothing leaves the barrel, and only you see and hear it. The game has no gunshot sound a script can play without firing a real bullet, so you hear the action cycle instead.

### Quick swap

| Action | Keyboard and mouse | Controller |
| --- | --- | --- |
| Show the parts (hold) | Bind under Settings > Key Bindings > FiveM | Bind there too |
| Choose a part slot | Mouse wheel or arrow keys | D-pad up / down |
| Step it to the next part you carry, or off | Left mouse | RT |
| Fit the changes | Let go of the key | Let go |

Quick swap has no default key, because every key near WASD is already taken on most servers. Set one with `Config.quick.key`, or let players bind their own. While the key is held you can't fire, and the weapon wheel is paused. The swap is cancelled if you die, ragdoll, get into a vehicle or water, or change weapons. Finishes and camos stay on the bench.

Players can rebind the open key under Settings > Key Bindings > FiveM. `Config.key` and `Config.padKey` set the defaults. A short controls hint (Cortex Lib, bottom right) shows while the bench is open, with only the keys the screen doesn't already show, and the parts list stops above it.

The bench closes by itself if you get hurt, ragdoll, fall, enter water or a vehicle, or swap weapons. It won't open in a vehicle, in water, while another menu has focus, or when there isn't room in front of you.

### Player settings

Under Cortex settings > Gunsmith, each player chooses:

- **Controls**: show or hide the controls hint.
- **Depth of field**: blur the world behind the weapon. Turn it off on low-end PCs.

With reduced motion in Cortex Lib's presentation settings, the camera cuts straight to the bench and finishes change without the spin.

## Configuration

Everything is in `config.lua`:

- `Config.key`, `Config.padKey`, `Config.command`, `Config.openOnUse`: how the bench opens.
- `Config.quick`: the quick swap's key (none by default), its controller button, or `enabled = false` to remove it.
- `Config.access`, `Config.blockedWeapons`: who may use it (anyone by default) and which weapons it never opens for.
- `Config.inventory`: `'auto'` picks the inventory that is running. Name one (`'ox'`, `'qb'`, `'esx'`, `'standalone'`) to force it.
- `Config.items`: item name mapping.
- `Config.standalone.remember`: without an inventory, remember each player's setup per weapon (by license).
- `Config.tint`: turn tints off, or require an item per change (`item = 'weapontint'`).
- `Config.livery`: Mk II camo colours.
- `Config.bench`: how far the first-person view looks down, field of view, depth of field, the key light and the light on the parts list's models, the pose other players see, turn speed, and switches for the flashlight beam, the blank and controller rumble.
- `Config.sounds`: native sounds for open, browse, fit, take off, finish, the blank, error and close.

`shared/catalog.lua` lists every weapon, part, slot and item. You can edit labels or add a part there. A part without an item can only be fitted on standalone servers.

### Game packs

On startup Gunsmith reads supported FiveM `WEAPONINFO_FILE` and `WEAPONINFO_FILE_PATCH` metadata from running resources. Existing catalogue entries win. Packs need readable XML and supported attachment points or the default tint palette. If a manifest only exposes wildcards, list concrete files and restart Gunsmith.

```lua
Config.packs.files['my-pack'] = { 'data/weapons.meta' }
Config.packs.ignore['other-pack'] = true
Config.packs.components.COMPONENT_EXAMPLE = { slot = 'finish', item = 'my-finish', label = 'Sunset' }
```

Set `Config.packs.enabled = false` to disable imports. `Config.autoItems` matches unique registry names that differ only in case, hyphens or underscores. Explicit `Config.items` mappings take priority. Add any missing items to your inventory yourself. Restart Gunsmith after changing a pack or mappings.

### RP stations

By default the bench opens anywhere for free. A nonempty station list restricts access to those locations and disables quick swap. The server checks range, job grade and optional ACE on access and on each edit. The closest station in range wins. Example with a minimum job grade of 1 and a cash fee of 50 per saved edit in the game economy.

```lua
Config.stations = {
    { coords = vector3(22.0, -1107.0, 29.8), radius = 2.0, label = 'Workshop',
      jobs = { mechanic = 1 }, price = 50, blip = true }
}
```

Replace the example coordinates for your map. Omit `jobs` for public use. Add `ace = 'gunsmith.use'` for an ACE gate. Set `blip = false` to hide the map marker. Jobs and cash require a supported framework. Use zero fees without an economy.

### Language

Choose `en`, `es`, `pt-BR`, `fr` or `de`. This translates controls, status messages and menus. Model names and option labels come from the catalogue or pack.

Set `Config.Locale`, or switch without editing files with `setr cortex_gunsmith_locale <code>` in `server.cfg`. Text comes from `locales/<code>.json` (flat keys, `{placeholders}`), and missing keys fall back to English. To add a language, copy `en.json` and translate the values.

## How changes are checked

The server owns every change. Each bench session is tied to the player's weapon item (slot and serial). The server checks that the player still holds it, that the part fits that weapon and slot, and that they carry the part. It applies one change at a time and then re-reads the inventory. If the weapon in the slot has changed, the change is refused and nothing is taken. If writing the weapon fails after the part was taken, the part goes back. If the part coming off no longer fits in the player's pockets, the weapon is put back as it was.

## Exports

Client:

```lua
exports['cortex-gunsmith']:open()     -- open the bench for the weapon in hand
exports['cortex-gunsmith']:close()    -- close it, putting the weapon back
exports['cortex-gunsmith']:isOpen()   -- true while the bench is open
```

Server:

```lua
exports['cortex-gunsmith']:isOpen(source)                 -- true while that player has the bench open
exports['cortex-gunsmith']:useItem(event, item, inventory) -- ox_inventory item callback (see Using an item)
```

## Troubleshooting

- **Missing UI or files**. Use the versioned release ZIP, check for nested folders and confirm that `web/dist/index.html` is present.
- **Missing pack**. Check the server console after start, the pack's start order and the explicit paths above.
- **The bench doesn't open:** hold a weapon first. It won't open in a vehicle, while swimming or falling, or for weapons in `Config.blockedWeapons`. Check the key under Settings > Key Bindings > FiveM.

## License

The Free Use License allows you to run Gunsmith on FiveM servers you own or administer, including commercial servers. You can read and edit the files for your server. Share the official download link. Resale and redistribution are prohibited. See [LICENSE](LICENSE) for the full terms.

## More from Cortex

Cortex Gunsmith is free and stays free.

> **Running Cortex Gunsmith on a police or RP server?** Complete the patrol stack with [**Cortex LEO Kit**](https://gsdmods.com/scripts/cortex-leo-kit?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=leo-hook) — `MDT`, `PolCam`, `Arges`, `Radar`, `SceneKit`, `Radio`, `Caseboard`, `Whiteboard`, `Binoculars`, `Flashlight` (plus our upcoming 3D Bumper Grappler) in one lifetime purchase on the same free library.

### Standout Paid Scripts

| Script | What it adds |
| --- | --- |
| [**Cortex PolCam**](https://gsdmods.com/scripts/cortex-polcam?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=polcam) | Helicopter FLIR camera with vehicle/ped tracking, thermal/NVG & synced searchlight |
| [**Cortex MDT**](https://gsdmods.com/scripts/cortex-mdt?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=mdt) | Full police CAD/MDT with live PolCam/CCTV feeds (pairs natively with free `ALPR` & `Dispatch`) |
| [**Cortex Arges**](https://gsdmods.com/scripts/cortex-arges?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=arges) | Remote articulated patrol roof spotlights with look-to-aim, car tracking & QR remote |
| [**Cortex Caseboard**](https://gsdmods.com/scripts/cortex-caseboard?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=caseboard) & [**Whiteboard**](https://gsdmods.com/scripts/cortex-whiteboard?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=whiteboard) | Red-string detective corkboards & 28 live drawable boards everyone sees in real time |
| [**Cortex Computer**](https://gsdmods.com/scripts/cortex-computer?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=computer) | Playable in-world desktop computers & synced multi-monitor setups |
| [**New & Full Catalog →**](https://gsdmods.com/scripts?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=catalog) | Zoned Holiday Weather, Synced NYE Fireworks, 3D Police Bumper Grappler, Banking, Vending, HUD & more |

### Save with Bundles (One-Time or All-Access)

- [**Cortex LEO Kit**](https://gsdmods.com/scripts/cortex-leo-kit?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=bundle-leo) — Complete unified police stack in one lifetime purchase.
- [**Cortex Complete**](https://gsdmods.com/scripts/cortex-complete?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=bundle-complete) — 21-script Season 1 lifetime collection, zero subscription.
- [**Cortex Interface Kit**](https://gsdmods.com/scripts/cortex-interface-kit?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=bundle-interface) — HUD, Chat, Spawn, Multicharacter & Loading Screen in one design.
- [**Cortex All-Access**](https://gsdmods.com/scripts/cortex-all-access?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=bundle-all-access) — Every current paid script + every new release on day one (monthly or annual).

### Support, Updates & Seasonal Sales

- **Discord:** [discord.gg/gsdmods](https://discord.gg/gsdmods) — setup help, config presets, release pings & holiday sales
- **Docs:** [gsdmods.com/docs](https://gsdmods.com/docs?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=docs) · **Catalog:** [gsdmods.com/scripts](https://gsdmods.com/scripts?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=footer-store)

### All Free Cortex Scripts

[`cortex-lib`](https://github.com/IEver3st/cortex-lib) · [`cortex-daily`](https://github.com/IEver3st/cortex-daily) · [`cortex-echo`](https://github.com/IEver3st/cortex-echo) · [`cortex-gunsmith`](https://github.com/IEver3st/cortex-gunsmith) · [`cortex-alpr`](https://github.com/IEver3st/cortex-alpr) · [`cortex-thrusters`](https://github.com/IEver3st/cortex-thrusters) · [`cortex-pause`](https://github.com/IEver3st/cortex-pause) · [`cortex-admin`](https://github.com/IEver3st/cortex-admin-releases) · [`cortex-drone`](https://github.com/IEver3st/cortex-drone) · [`cortex-droneraces`](https://github.com/IEver3st/cortex-droneraces) · [`cortex-megaphone`](https://github.com/IEver3st/cortex-megaphone) · [`cortex-newspaper`](https://github.com/IEver3st/cortex-newspaper) · [`cortex-minigames`](https://github.com/IEver3st/cortex-minigames) · [`cortex-atmrobbery`](https://github.com/IEver3st/cortex-atmrobbery) · [`cortex-vendrobbery`](https://github.com/IEver3st/cortex-vendrobbery) · [Cortex Dispatch (Free)](https://gsdmods.com/scripts/cortex-dispatch?utm_source=github&utm_medium=social&utm_campaign=cortex-gunsmith&utm_content=free-dispatch)
