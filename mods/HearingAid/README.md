# Hearing Aid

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

## Multiplayer

Designed for multiplayer: arm breaking, fitting and battery changes run as timed actions on the
server; the trait change happens on the player's side and is sent to the server.

## Translations

English, Polish.

## Status

Not yet tested in-game, especially in multiplayer.
