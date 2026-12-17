# Hearing Aid

**Steam Workshop:** https://steamcommunity.com/sharedfiles/filedetails/?id=3857824244

A hardcore, craftable hearing aid for Project Zomboid, Build 42. It partly makes up for the
**Deaf** trait (-12 points) — but you have to suffer for it.

## How it works

- Worn in the ears (earring slot), a charged hearing aid turns **Deaf** into **Hard of Hearing**
  and cancels **Hard of Hearing** completely.
- It runs on a battery: a full battery lasts about **3 in-game days**. When it dies, or when you
  take the aid off, the traits come back (only the ones the aid changed).
- Right-click the aid → **Replace Hearing Aid Battery** to put in the fullest battery you carry.
  The old battery is given back.

## Getting one

1. **Assemble** (crafting menu, Electrical): *Assemble Hearing Aid*
   - Requires: **Electrical 4** and **First Aid 4**
   - Consumes: earbuds, microphone, amplifier, electric wire, 2× electronics scrap, battery, glue
   - Tools (kept): screwdriver, tweezers
   - Gives an *Unfitted Hearing Aid*
2. **Fit** (right-click the unfitted aid): *Fit Hearing Aid*
   - Requires **both arms broken**, and **at least one of them an open fracture**
   - Arm pain makes the action slower.

**Rare find:** about 1 in 2137 dead zombies carries a fitted hearing aid. It always comes with an **empty battery**, so you have to insert a charged one before it does anything. It uses its own clothing model, so it never replaces any vanilla earrings.

## Breaking arms

Right-click the world:

- **Break Your Own Arm → Left / Right** — only for your **first** arm (no arm broken yet).
- **Break Arm: <player> → Left / Right** — the **second** arm has to be broken by another player
  standing next to you.
- Both need a **blunt weapon** in your main hand.
- **Allow Others to Break My Arms** — a player's arms can be broken by others only after they
  turn this on.
- Every break has a **50% chance to be an open fracture** (fracture + deep wound). Treat it right
  away: bandage, disinfect, stitch, splint. The open fracture still counts after stitching, until
  the bone heals. A natural fracture with a deep wound on the same arm also counts.

## Batteries: charging, wear and improvised cells

The power grid goes down, so charging needs a **generator** (or a car battery).

- **Battery Charger** — crafting (Electrical 3): 2× electric wire, 3× electronics scrap, light bulb,
  duct tape; screwdriver (kept).
- Put the charger **on the ground** and right-click it → **Battery Charger**:
  - **Charge from Electricity (Generator)** — the charger's square must have power.
  - **Charge from Car Battery** — carry a car battery; it loses 5% charge per full battery charged.
  - A full charge takes a while; you have to stay next to the charger.
- **Wear:** every full charge removes **10 points of capacity** (partial charges count
  proportionally). A battery charges only up to its capacity, so it lasts less and less.
  At **5% or less it is dead** and can no longer be charged. Charged batteries show their
  capacity in the name, e.g. *Battery (capacity 70%)*.
- **Improvised Battery Cell** — crafting (Electrical 5): any battery (as the casing), charcoal,
  salt, electric wire, duct tape; screwdriver (kept). Charge it in the charger and it becomes a
  battery with **60% capacity**. Dead batteries are good casings.
- Swapping the battery in the hearing aid keeps each battery's capacity.

All numbers are constants at the top of `lua/shared/HearingAid/HA_Battery.lua`.

## Multiplayer

Designed for multiplayer: arm breaking, fitting and battery changes run as timed actions on the
server; the trait change happens on the player's side and is sent to the server.

## Translations

English, Polish.

## Status

Not yet tested in-game, especially in multiplayer.
