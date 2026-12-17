# Project Zomboid Mods

A collection of mods for **Project Zomboid** (Build 42).

## Mods

| Mod | Description | Build | Workshop |
|---|---|---|---|
| [HearingAid](mods/HearingAid) | A hardcore, battery-powered hearing aid that softens the *Deaf* trait. Fitting it requires both arms broken (one an open fracture). Includes a generator-powered battery charger with battery wear and improvised battery cells. | 42 | [Link](https://steamcommunity.com/sharedfiles/filedetails/?id=3857824244) |

## Installation

Easiest: subscribe on the Steam Workshop (link in the table) — the game downloads the mod for you, also when joining a server.

Manual install:

Copy the mod's folder from `mods/` (e.g. `mods/HearingAid`) to:

```
%USERPROFILE%\Zomboid\mods\
```

Then enable the mod in the in-game **Mods** menu. For multiplayer, the mod must also be installed on the server.

## Mod layout (Build 42)

```
mods/<ModName>/
├── common/            # files shared by all game versions (folder required by the game)
└── 42/
    ├── mod.info
    └── media/
        ├── scripts/   # items, recipes (craftRecipe)
        └── lua/
            ├── client/
            ├── server/
            └── shared/
                └── Translate/<LANGUAGE>/*.json
```
