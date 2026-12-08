# Development Roadmap

Phases are ordered by learning value and dependency. **Do not mark a phase complete until its exit gate is met and `STATUS.md` is updated.** No time estimates are made yet: the source workflow, asset readiness, and team capacity are not known.

Requirement IDs for each phase, per-phase task breakdowns, and the evidence each gate needs are in [GAME_DEVELOPMENT_SPEC.md](GAME_DEVELOPMENT_SPEC.md) §9.4 and §10 (draft). This roadmap stays authoritative for phase scope and gates.

## Phase overview

| Phase | Name | Status | Depends on |
|---|---|---|---|
| P0 | Design alignment and project setup | COMPLETE 2026-12-08 | — |
| P1 | Throw-feel prototype | IN PROGRESS | P0 owner decisions and source workflow |
| P2 | Animal reaction vertical slice | NOT STARTED | P1 |
| P3 | Reward and unlock progression | NOT STARTED | P2 |
| P4 | Persistence and multiplayer hardening | NOT STARTED | P3 |
| P5 | Content, polish, and release readiness | NOT STARTED | P4 and owner release approval |
| P6 | Post-MVP expansion and monetization | NOT STARTED | P5 evidence and owner approval |

## P0 — Design alignment and project setup

**Goal:** Give every agent one shared, owner-reviewable plan and confirm the project source workflow before implementation.

**Work:** Review proposed hook and MVP in `GAME_DESIGN.md`; record owner decisions; inspect Studio/project state; choose a single source of truth and document any toolchain. Resolve only decisions needed to start the prototype.

**Exit gate:** Owner approves the core throw/reaction direction and prototype scope; project sync approach is known; no agent is editing an untracked duplicate project.

**Result 2026-12-08:** Gate met. D-01, D-02, D-03, D-05 and the D-07 prototype default are approved; the Rojo workflow is documented in `TECHNICAL_PLAN.md` §8; the owner installed Rojo and connected Studio, which showed the three mapped folders (P0-T6 passed). Only `default.project.json` exists. D-27 (world geometry) and D-28 (git) were approved later the same day, so P1-T2 is unblocked. Still open and not blocking P1 code: C-01, C-02, C-04 and D-08 onward (see `STATUS.md`).

## P1 — Throw-feel prototype

**Goal:** Prove that aiming, throwing, and receiving clear feedback feels good before building progression.

**Scope:** One test habitat, one food, one target animal or test target, aim preview, release, hit/miss feedback, desktop and touch controls, server-validated outcome. No currency economy, saving, shops, or content breadth.

**Exit gate:** A new tester can aim and throw without explanation; hit/miss outcomes are consistent; controls work on desktop and touch; server rejects invalid/repeated requests; owner approves the throw feel.

## P2 — Animal reaction vertical slice

**Goal:** Test whether distinct animals and food choices make the interaction replayable.

**Scope:** Three animals, three foods, a small readable preference/reaction set, clear feedback for a preference match, miss reactions, reusable behavior/configuration.

**Exit gate:** Each animal is distinguishable by behavior or presentation; preference matches are legible; adding a reaction does not require duplicating the entire gameplay system; playtest feedback supports continuing with this hook.

## P3 — Reward and unlock progression

**Goal:** Add a short, understandable reason to repeat the interaction.

**Scope:** Server-owned currency, food inventory/selection, one throw-related upgrade, one animal unlock, clear costs/rewards and progress UI. Tune only enough to play through the first unlock.

**Exit gate:** Valid interactions pay out once; misses and invalid throws cannot award currency; the first unlock is reachable and understandable; free progression is usable without purchases.

## P4 — Persistence and multiplayer hardening

**Goal:** Preserve progress and make shared play reliable.

**Scope:** Versioned persistent profile, load/save failure handling, rejoin behavior, multiple players feeding in the same habitat, synchronized reaction results, cleanup and server performance review.

**Exit gate:** Progress survives leave/rejoin; simulated load/save failures do not erase an existing profile; multiple players cannot duplicate rewards by racing or replaying requests; mobile and desktop multiplayer checks pass.

## P5 — Content, polish, and release readiness

**Goal:** Turn the validated vertical slice into a small, understandable public MVP.

**Scope:** Complete MVP content and one habitat, onboarding, sound/visual polish, accessibility/readability, basic analytics for funnel and session quality, economy tuning, platform compliance and release checklist.

**Exit gate:** Owner accepts the build; first-session path is clear; core bugs are resolved; persistence, multiplayer, and device checks are complete; all purchase flows (if later approved) are tested separately before launch.

## P6 — Post-MVP expansion and monetization

**Goal:** Expand only in response to player evidence and owner-approved priorities.

Candidate work: new animals/foods/habitats, achievements, limited events, optional cosmetics, social features, or other retention systems. Reassess each against fun, fairness, development cost, and measured player behavior. Do not add daily streak pressure, trading, rebirth, paid power, or randomized paid rewards by default.

**Exit gate:** Each addition has an approved design, clear success measure, test plan, and compatible server/data changes. Monetization remains optional and the core interaction remains enjoyable without spending.

## Multi-agent work rules

- One phase is active at a time unless the owner explicitly approves parallel phase work.
- Within an active phase, agents may take independent, file-disjoint tasks only after recording ownership in `STATUS.md`.
- Do not split two agents across the same Luau module, shared configuration, or UI scene concurrently.
- A design/asset task can run in parallel with code only when its output contract is explicit and the code owner has agreed to it.
- The agent finishing a task records evidence and hands off the next exact action in `STATUS.md`.

## Cross-phase risks to watch

| Risk | Early signal | Response |
|---|---|---|
| Similarity to the existing game | Players describe the loop as just throwing farther to collect animals | Make preference discovery and expressive reactions the tested hook; do not expand clone-like progression |
| Throw feels random or awkward | Frequent unclear misses, especially on touch | Tune controls and preview in P1 before economy/content |
| Exploit-prone rewards | Client tells server what it hit or how much it earned | Resolve hit and reward on server; reject malformed/replayed requests |
| Scope grows before fun is proven | New zones, inventories, or monetization precede P2 | Return to the current phase gate and defer additions |
| Data loss | Load failures overwrite progress or saves are assumed successful | Gate public release on P4 failure/rejoin checks |
