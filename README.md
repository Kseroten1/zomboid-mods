# Project Zomboid Mods

A collection of mods for **Project Zomboid** (Build 42).

## Mods

| Mod | Description | Build |
|---|---|---|
| [HearingAid](mods/HearingAid) | A craftable hearing aid. Worn in the ears, it cancels the *Deaf* and *Hard of Hearing* traits; take it off and they come back. | 42 |

## Installation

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
