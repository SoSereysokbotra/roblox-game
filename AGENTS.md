# Agent Entry Point

This file is the operating guide for AI agents working on **Throw Food at Animals**. Read it before changing project files.

## Read first

1. [README.md](README.md) — project at a glance and documentation map.
2. [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) — intended player experience and what is or is not decided.
3. [docs/ROADMAP.md](docs/ROADMAP.md) — phases, dependencies, and completion gates.
4. [docs/TECHNICAL_PLAN.md](docs/TECHNICAL_PLAN.md) — technical boundaries and recommendations.
5. [docs/STATUS.md](docs/STATUS.md) — current task, open questions, and handoff.
6. [docs/GAME_DEVELOPMENT_SPEC.md](docs/GAME_DEVELOPMENT_SPEC.md) — requirement IDs, acceptance criteria, client/server contract, edge cases, test evidence, and phase task breakdown. It is subordinate to documents 2–5; most of it is `PROPOSED` until the owner approves it.

## Project rules

- The owner is the design decision maker. A `PROPOSED` recommendation is not approval. Do not silently turn an open design question into a permanent feature or architecture decision.
- Work only on the active phase and the task recorded in `STATUS.md`. If the task is unclear or conflicts with these documents, report the conflict and ask the owner before expanding scope.
- The project uses Rojo (D-05, approved 2026-12-08). Code lives only in the workspace and follows `default.project.json` and `docs/TECHNICAL_PLAN.md` §8. Never edit code in Studio, and do not create a second project file or layout. Inspect the existing project before adding assets, dependencies, or other tools.
- Before working, claim a bounded task in `STATUS.md`: agent, task ID, files owned, and expected result. Do not edit files another active agent has claimed. Split work by files or wait for the claim to clear.
- Keep changes small and reviewable. Do not create adjacent features “for completeness.” Update the owning phase and status when work is handed off.
- **Version control:** one logical change per commit — never bundle unrelated files, and never use a placeholder subject like `first commit` or `update`. Use `type(scope): summary` (`feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `chore`). Work that touches `src/` goes on a short-lived `type/slug` branch, merged back with `--ff-only`. Never force-push, rebase, or rewrite pushed history; push only when the owner asks. Full policy: `docs/TECHNICAL_PLAN.md` §8.4.
- The server is authoritative for hits, inventory, currency, unlocks, and saved progress. Never accept a client-reported hit, target, reward amount, or ownership claim as truth.
- Keep input and UI usable on touch devices as well as keyboard/mouse. Prefer shared configuration and reusable behavior over one-off scripts per food or animal.
- Verify changes using the project's available checks. If no automated check exists, provide exact manual Roblox Studio steps and state what could not be verified. Do not claim a feature works without evidence.
- Do not publish the experience, make purchases, or change live Roblox settings as part of an implementation task unless the owner explicitly authorizes that external action.

## Handoff format

When finishing or pausing a task, update `docs/STATUS.md` with:

- Task and files completed.
- Verification performed and its result (or what remains unverified).
- New issue, risk, or decision needed; otherwise write `None found`.
- The single clearest next task and its dependencies.
- Release the task claim. Never leave a stale claim marked active.

## Source of truth

For current implementation state, `STATUS.md` is authoritative. For intended player experience, `GAME_DESIGN.md` is authoritative. For phase scope and gates, `ROADMAP.md` is authoritative. If they disagree, do not guess: record the mismatch in `STATUS.md` and request owner direction.
