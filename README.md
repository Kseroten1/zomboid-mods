# Project Zomboid Mods

Kolekcja modów do **Project Zomboid** (Build 42).

## Mody

| Mod | Opis | Build |
|---|---|---|
| [HearingAid](mods/HearingAid) | Craftowalny aparat słuchowy. Noszony w uszach znosi cechy *Głuchy* i *Niedosłyszący*, a po zdjęciu cechy wracają. | 42 |

## Instalacja

Skopiuj folder moda z `mods/` (np. `mods/HearingAid`) do:

```
%USERPROFILE%\Zomboid\mods\
```

Potem włącz mod w menu **Mody** w grze. W multiplayerze mod musi być też na serwerze.

## Struktura moda (Build 42)

```
mods/<NazwaModa>/
├── common/            # pliki wspólne dla wszystkich wersji (folder wymagany przez grę)
└── 42/
    ├── mod.info
    └── media/
        ├── scripts/   # przedmioty, przepisy (craftRecipe)
        └── lua/
            ├── client/
            ├── server/
            └── shared/
                └── Translate/<JĘZYK>/*.json
```
