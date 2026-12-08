# Throw Food at Animals

An original Roblox experience in planning. Players choose food, aim and throw it toward animals, see playful reactions, earn in-game rewards, and unlock more content.

The game concept is selected. The specific hook, controls, MVP boundaries, and project sync setup below are still proposals until the owner approves them.

## Agent orientation

Start with [AGENTS.md](AGENTS.md), then read:

| Document | Use it for |
|---|---|
| [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) | Player experience, proposed MVP, known competitor, open design decisions |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Phase order, deliverables, dependencies, exit gates |
| [docs/TECHNICAL_PLAN.md](docs/TECHNICAL_PLAN.md) | Luau architecture, trust boundaries, technical recommendations |
| [docs/STATUS.md](docs/STATUS.md) | Current phase, active work claims, blockers, next action |
| [docs/GAME_DEVELOPMENT_SPEC.md](docs/GAME_DEVELOPMENT_SPEC.md) | Agent-ready requirements, acceptance criteria, server/client contract, test plan, phase tasks (draft; mostly `PROPOSED`) |

## Current state

- **Stage:** P1 (throw-feel prototype) in progress. P0 is complete.
- **Platform:** Roblox Studio.
- **Language:** Luau.
- **Sync:** Rojo, installed and connected to Studio. The project file is `default.project.json` and code goes in `src/` (see `docs/TECHNICAL_PLAN.md` §8). World geometry is built in Studio, exported as `.rbxm`, and mapped through the project file (D-27).
- **Version control:** git (D-28).
- **Done in P1:** P1-T1 shared contracts (food definition, trajectory math, remotes, codes) and P1-T3 server `ThrowService` (validation, launch, flight, resolution).
- **Next step:** P1-T2 greybox habitat with the tagged throw zone and hit volumes, then P1-T4–T6 (input, aim preview, presenter). See `docs/STATUS.md`.

The initial research shared by the owner is a useful genre and systems checklist. It is not treated as validated market research. The exact-name competitor and the proposed differentiation are documented in `docs/GAME_DESIGN.md`.
