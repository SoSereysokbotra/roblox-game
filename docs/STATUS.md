# Project Status and Handoff

**Last updated:** 2026-12-08  
**Overall status:** IN PROGRESS  
**Current phase:** P1 — Throw-feel prototype  
**Current implementation:** Shared contracts (`src/shared`) plus a server-only throw service (`src/server`). No client controllers, assets, or Studio geometry yet, so nothing is playable. **Progress is temporary and not saved** (SAVE-09).

## What is established

- The selected project concept is **Throw Food at Animals**.
- Target platform is Roblox Studio; implementation language is Luau.
- The intended high-level loop is choose food → aim → throw → animal reaction → reward → unlock/upgrade → repeat.
- This is a playful feeding interaction, not a combat game.
- The owner supplied genre/system research; it is treated as a brainstorming checklist, not validated market evidence.
- The public Roblox listing for **Throw Food For Animals** documents an overlapping concept and loop. See `GAME_DESIGN.md` for the comparison and recommended differentiation.
- **Owner approvals, 2026-12-08:** D-01 (personalities/preferences + skillful throws hook), D-02 (GAME_DESIGN §5 MVP scope), D-03 (casual/family-friendly; touch and desktop equal priority, which resolves C-03), and the D-07 prototype default (hold-and-release aim with landing marker; final scheme decided at the P1 gate).
- **D-05 approved 2026-12-08: Rojo.** The workspace is the source of truth for code. Layout and rules are in `TECHNICAL_PLAN.md` §8.
- **P0-T6 PASSED 2026-12-08 (owner):** Rojo is installed and the Studio plugin connects to `rojo serve`. Studio showed `ReplicatedStorage.Shared`, `ServerScriptService.Server`, and `StarterPlayer.StarterPlayerScripts.Client` with no extra project layout. **P0 is complete**; see `ROADMAP.md`.
- **Owner decisions, 2026-12-08 (second batch):**
  - **D-27 APPROVED:** world geometry is built in Studio, exported as `.rbxm` into the workspace, and mapped through `default.project.json` (`TECHNICAL_PLAN.md` §8.2).
  - **D-28 APPROVED:** git is initialized and the P1 state is committed.
  - **Standard throw speeds APPROVED as P1 placeholders:** 55–100 studs/s at 40° with a 0.6-stud projectile radius, now recorded in spec §5; greybox targets must sit roughly 20–50 studs from the throw zone (spec HAB-05).
  - **Runtime remotes stay in `ReplicatedStorage.Remotes`**, a sibling of the Rojo-managed `Shared` folder.
  - **D-20:** propose a pinned Rokit toolchain with exact versions; do not install until the owner approves. Proposal recorded in `TECHNICAL_PLAN.md` §8.5.

## Current task

**P1-T1 and P1-T3 are complete (2026-12-08).** The shared contracts in `src/shared` are treated as a fixed contract: changing `FoodDefinitions`, `TrajectoryMath`, `Remotes`, `ThrowCodes`, or the new `ThrowRules` needs the agreement of the agents depending on them, recorded here (spec §10.3).

**Next, in order:**

1. **P1-T2 — Greybox habitat + test target volumes** (HAB-05). **Unblocked by D-27.** It must also satisfy the tag contract in `src/server/ThrowConfig.luau`: tag the throw-zone part `ThrowZone`, body volumes `TargetBody`, feed volumes `TargetFeed`, tag the BasePart itself, and keep targets ~20–50 studs from the zone. This is what makes HIT/GREAT/NEAR_MISS reachable.
2. **P1-T4 — Input controller + desktop adapter + aim preview**; **P1-T5** touch adapter; **P1-T6** throw presenter. All depend only on P1-T1 and can be file-disjoint. Preview clients must use `Shared.ThrowRules.OriginOffset` and `workspace.Gravity` so the preview matches the server.
3. **P1-T7 — Exploit and validation test pass** (TST-SEC-1..4) against P1-T3; then **P1-T9** playtest.

Done in P0: P0-T1..P0-T6 (P0-T6 passed 2026-12-08). Still open and not blocking P1 code: C-01, C-02, C-04, and D-08 onward; D-04 stays open until the P1 gate (spec §2.4 and §11).

Code goes only in `src/` according to `default.project.json`. Do not create another project layout.

## Open questions

| ID | Question | Blocks |
|---|---|---|
| ~~D-01 / D-02~~ | Hook and MVP scope: **APPROVED 2026-12-08** | — |
| ~~D-03~~ | Audience and device priority: **APPROVED 2026-12-08** (touch and desktop equal; not mobile-first) | — |
| D-04 | Which throw-feel approach should the prototype compare/target? | Final physics choice; P1 may test reversible options |
| ~~D-05~~ | Source of truth and sync: **APPROVED 2026-12-08, Rojo** | — |
| ~~D-27~~ | World geometry tracking: **APPROVED 2026-12-08** (Studio build → `.rbxm` export → project map) | — |
| ~~D-28~~ | Version control: **APPROVED 2026-12-08**, git initialized | — |
| D-20 | Automated tooling: proposal recorded in `TECHNICAL_PLAN.md` §8.5 (Rokit-pinned selene/stylua/luau-lsp/lune); **awaiting owner approval before install** | Not blocking; manual Studio verification continues |
| D-06 | Is a shared small-server habitat the desired multiplayer direction? | Multiplayer scope, later phase |
| D-07..D-26 | Detailed design and technical decisions (aim scheme, food ownership, animal count, preferences, upgrade, unlock rule, persistence policy, tooling, and more) | Listed with defaults and "needed by" points in `GAME_DEVELOPMENT_SPEC.md` §11 |

Detailed recommendations live in `GAME_DESIGN.md` and `TECHNICAL_PLAN.md`. Do not create a separate issue file until there are actual implementation defects or blockers to track.

## Current issues and risks

- **Nothing has been executed yet.** No Luau/Lune/Rojo/selene binary is on PATH in the agent shell, so P1-T1 and P1-T3 have been checked by close reading, not by running them (D-20 proposal in `TECHNICAL_PLAN.md` §8.5 would fix this).
- **P1-T1 Studio smoke test is still unrecorded.** The owner's 2026-12-08 reply left the result as the placeholder `[PASS/FAIL — paste what Output printed]`. Paste the Output and this line is updated; until then P1-T1 is unverified in Studio.
- **The habitat tag contract does not exist yet.** Until P1-T2 tags a `ThrowZone` and the hit volumes (`ThrowConfig.luau`), the server skips the zone check with one warning and every throw can only resolve as `MISS`. The skip is deliberately a warning, not a silent pass, and it is removed with the zone check at P1-T2.
- **P1-T3 depends on untested Roblox APIs.** The flight uses `Workspace:Spherecast`, `GetPartBoundsInRadius`, and `Workspace:GetServerTimeNow`; they are used as documented but have not been run. The first Studio session must confirm them.
- **No rewards are paid anywhere yet** (P3). `ThrowService` deliberately reports outcomes only, so a P1 build cannot be mistaken for a scoring build.
- **Direct competitor exists.** The design needs a confirmed differentiator before broad content production.
- **No playtest evidence exists.** The proposed core loop and audience are hypotheses.
- **Document mismatches recorded, not resolved** (details and recommended readings in `GAME_DEVELOPMENT_SPEC.md` §2.4):
  - C-01: TECHNICAL_PLAN §5 ("defer DataStore until the progression slice") vs ROADMAP (persistence in P4).
  - C-02: ROADMAP puts food selection in P3, but the P2 gate needs three selectable foods.
  - ~~C-03~~: resolved 2026-12-08 by the owner's approval of D-03 (touch and desktop equal priority).
  - C-04: GAME_DESIGN §5 does not say whether the animal unlock is one of the three MVP animals or a fourth.

## Active agent claims

| Task | Agent | Files owned | State |
|---|---|---|---|
| None | — | — | No task claimed (P1-T3 released 2026-12-08) |

Before parallel work begins, record agent/task/file ownership here. Remove or close entries at handoff.

## Latest handoff

```text
Task: P1-T3 — Server ThrowService (spec §6.3–6.7, SEC-01..06, PERF-01/02/04)
Agent: Buffy
Files changed: src/server/ThrowConfig.luau (new); src/server/ThrowService.luau (new);
  src/server/Main.server.luau (new); src/shared/ThrowRules.luau (new); src/shared/FoodDefinitions.luau
  (deep-frozen definitions); src/shared/TrajectoryMath.luau (MAX_STEPS now widens the step);
  docs/GAME_DEVELOPMENT_SPEC.md (§5 speed/radius rows, HAB-05 distance, §6.1 geometry row, §11
  D-27/D-28, change log); docs/TECHNICAL_PLAN.md (§8.2 D-27, §8.4 git, new §8.5 D-20 proposal);
  docs/ROADMAP.md (P0 result note); README.md; this file
Outcome: the server now owns every throw from request to resolution.
  - ThrowService runs the §6.6 checklist in order: payload shape, token bucket (3, 2/s), sequence,
    living character with a root part, throw zone, equipped food, cooldown with 50 ms grace,
    in-flight cap (3), then normalize. Every failure is a reason-coded ThrowRejected to the
    thrower only and increments a per-player counter (SEC-05); no failure changes gameplay state.
  - The server builds the launch itself: origin = root position + Shared.ThrowRules.OriginOffset,
    speed from power via TrajectoryMath.launchVelocity, gravity from Workspace.Gravity ×
    GravityScale. The client supplies only direction and power.
  - One Heartbeat loop steps all in-flight throws in 0.01 s sub-steps, sphere-casting each segment
    with the food's ProjectileRadius. Feed zone -> GREAT, body -> HIT, environment within 4 studs
    of a body -> NEAR_MISS, anything else or the 4 s timeout -> MISS. Player characters are
    excluded from every cast (MP-02). Resolution removes the throw before broadcasting, so the
    later payout path (ECO-03) cannot double-resolve.
  - Broadcasts ThrowStarted (all clients) and ThrowResolved (all clients). No rewards (P3) and no
    reaction state (P2); those fields are added to the same payloads by their tasks.
  - ThrowConfig holds the §5 values and the Workspace tag contract: ThrowZone, TargetBody,
    TargetFeed on the BasePart itself, optional AnimalId attribute. P1-T2 must meet it.
  - Shared.ThrowRules.OriginOffset exists so the P1-T4/6 preview and visual use the same origin
    the server does; that is the only launch value shared with clients.
  - Cleanup on PlayerRemoving discards that player's in-flight throws without reward and clears
    their rate, cooldown, sequence and counter state (PERF-04).
  - FoodDefinitions now freezes each definition as well as the map. TrajectoryMath.solve widens
    its step when MAX_STEPS would be exceeded instead of returning a truncated arc.
  No client code, UI, habitat, or reward logic was added.
Verification and result: the four new/changed Luau files were re-read after writing and checked by
  hand for balanced syntax, require paths against the Rojo layout, and agreement with §6.3, §6.4,
  §6.6 and §6.7 (ordering, payload fields, outcome classification, caps). The Standard profile math
  was re-checked by hand (40°, 55–100 studs/s, gravity 196.2 -> ~15–55 studs of range, flight under
  1.1 s, inside the 4 s cap). None of this is an execution result.
Unverified: nothing was run. No Luau/Lune/Rojo/selene binary is on PATH in the agent shell, so there
  was no syntax check, no analysis, no `rojo serve`, and no Studio session. Specifically unproven: the
  Spherecast/GetPartBoundsInRadius/GetServerTimeNow calls, that the heartbeat loop keeps up, that a
  remote fired from a client is accepted end to end, and that the rejections fire in the intended
  order. The exact Studio steps to prove it are in the answer delivered with this handoff.
New issue / decision needed:
  - P1-T1's Studio smoke test was never recorded: the owner's reply kept the [PASS/FAIL] placeholder.
  - The throw-zone check is skipped with a one-time warning until P1-T2 tags a ThrowZone. Until the
    habitat exists, every accepted throw can only resolve MISS (unless the baseplate is hit first).
  - D-20 toolchain proposal is written (TECHNICAL_PLAN §8.5) and awaits owner approval; nothing was
    installed.
  - Owner should confirm the tag names (ThrowZone/TargetBody/TargetFeed) and the AnimalId attribute
    before P1-T2 builds geometry to them. They are implementation choices, reversible now, costly
    after the export exists.
Next task: P1-T2 — greybox habitat and tagged test targets (D-27 now approved), which makes the
  server's zone and hit tests real; or P1-T4/P1-T6 in the client files, which are file-disjoint.
Claim released: yes
```

Earlier handoffs (P1-T1, P0-T4, P0-T3, P0-T2):

```text
Task: P1-T1 — Shared throw contracts (one food definition, TrajectoryMath, remote definitions,
  outcome and reason codes)
Agent: Buffy
Files changed: src/shared/FoodDefinitions.luau (new); src/shared/TrajectoryMath.luau (new);
  src/shared/Remotes.luau (new); src/shared/ThrowCodes.luau (new); docs/ROADMAP.md (P0 COMPLETE,
  P1 IN PROGRESS, P0 result note); this file
Outcome: `src/shared` now holds the P1 contract everything else builds on.
  - FoodDefinitions: one "Standard" food (FOOD-01) with MinSpeed 55, MaxSpeed 100, LaunchAngle 40°,
    GravityScale 1, ProjectileRadius 0.6, Cooldown 0.8 s, ChargePeriod 1.6 s, and an empty icon.
    Values marked in spec §5 (angle, cooldown, charge period) are used as written; the speeds and
    radius are placeholders chosen for a ~15–55 stud reach at 40°.
  - TrajectoryMath: pure, instance-free arc math (THR-01/05, §6.7): horizontal aim normalization,
    power clamp/lerp to speed, launch velocity from a fixed angle, gravity vector, position at time,
    time to ground, and `solve()` which returns sampled points, landing point, and flight time.
    Both sides call `solve()` with the same food profile, so preview, visual, and server cannot drift.
    World gravity magnitude, ground Y, max flight time (4 s), and step (0.01 s) are caller options.
  - Remotes: names plus a single server-side create/get path and a client get path for the four P1
    remotes (RequestThrow, ThrowRejected, ThrowStarted, ThrowResolved). Runtime instances are created
    in `ReplicatedStorage.Remotes`, a sibling of the Rojo-managed `Shared` folder.
  - ThrowCodes: the THR-07 outcome set (GREAT/HIT/NEAR_MISS/MISS) and the §6.6 rejection reasons
    (MALFORMED, RATE_LIMITED, DUPLICATE, NO_CHARACTER, OUT_OF_ZONE, FOOD_MISMATCH, NOT_OWNED,
    COOLDOWN, TOO_MANY) with membership checks.
  No server service, client controller, UI, habitat, or gameplay was added.
Verification and result: All four files were re-read after writing and checked by hand for balanced
  Luau syntax, module require paths, and agreement with §4.2, §6.4, §6.6, §6.7 and §8.1.
  `default.project.json` already maps src/shared, so no project-file change was needed.
  A hand calculation of the Standard profile (40°, 55–100 studs/s, gravity 196.2) gives roughly
  15–55 studs of range and a flight under 1.1 s, inside the 4 s cap. This is arithmetic, not a test.
Unverified: Nothing was compiled or run. This shell has no Luau/Lune/Selene/Rojo on PATH, so no
  syntax check, no `rojo serve`, and no Studio session was possible (D-20 has no test runner yet).
  The modules are not required by any script yet, so even in Studio a check is only "does it load".
  That Rojo is installed and connects is the owner's report (P0-T6), not something this agent saw.
New issue / decision needed:
  - Tuning gap: spec §5 does not define MinSpeed/MaxSpeed/ProjectileRadius. The placeholder values need
    owner confirmation or playtest tuning at the P1 gate.
  - Implementation choices not in the spec, reversible at T2–T6: runtime remotes in
    `ReplicatedStorage.Remotes` instead of inside `ReplicatedStorage.Shared`; trajectory step default
    0.01 s (about 1 stud per sub-step at max speed); Standard food ID is the string `"Standard"`.
  - D-27 (world geometry tracking) now blocks P1-T2, and D-28 (git) is still open.
  - D-04 (throw method) stays open; P1-T8 is optional.
Next task: P1-T2 — greybox habitat and test target volumes (needs D-27 first), or start P1-T3
  (server ThrowService) on the server files now; the two are file-disjoint.
Claim released: yes
```

Earlier handoffs continued (P0-T4, P0-T3, P0-T2):

```text
Task: P0-T4 — Record D-05 (Rojo) and add the minimal Rojo project layout
Agent: Claude (planning agent)
Files changed: default.project.json (new); src/shared, src/server, src/client (new, empty);
  docs/TECHNICAL_PLAN.md (§2 note, §8 rewritten); docs/GAME_DESIGN.md (D-05); docs/GAME_DEVELOPMENT_SPEC.md
  (§1.2, A-15, §6.1, §9.4, §10.2, §11 with D-27 and D-28, change log); AGENTS.md (Rojo rule); README.md; this file
Outcome: Rojo is the approved sync tool; the workspace is the code source of truth; layout defined.
Verification and result: default.project.json parses as valid JSON. Rojo itself is not installed, so the
  project was NOT served or connected to Studio.
Unverified: That Rojo accepts the project file and Studio shows the three folders (P0-T6). The setup
  commands in TECHNICAL_PLAN §8.3 are from general knowledge; verify them against the Rojo docs.
New issue / decision needed: D-27 (world geometry tracking), D-28 (git). Rojo not installed.
Next task: P0-T6 — owner installs Rojo and the plugin and confirms connection; then P1-T1.
Claim released: yes
```

Earlier handoffs (P0-T3, P0-T2):

```text
Task: P0-T3 — Record owner approvals
Agent: Claude (planning agent)
Files changed: docs/GAME_DESIGN.md (§2 hook heading, §5 heading, §6 audience, §7 D-01..D-03 statuses);
  docs/GAME_DEVELOPMENT_SPEC.md (status labels, A-11..A-14, C-03 resolved, §9.4, §10.2, §11, change log);
  this file
Outcome: Owner approved D-01, D-02, D-03 (resolves C-03), and the D-07 prototype default on 2026-12-08.
Verification and result: Documentation-only change. The edited files were re-read for consistency.
Unverified: Nothing new.
New issue / decision needed: D-05 (source of truth/sync) still blocks all code.
Next task: P0-T4 — owner decides D-05; an agent records it in TECHNICAL_PLAN §8, then P1-T1 can be claimed.
Claim released: yes

Task: P0-T2 — Draft agent-ready game development specification
Agent: Claude (planning agent)
Files changed: docs/GAME_DEVELOPMENT_SPEC.md (new); cross-links in README.md, AGENTS.md,
  docs/ROADMAP.md; this file (current task, open questions, issues, handoff)
Outcome: Draft spec with requirement IDs and acceptance criteria, client/server contract,
  data responsibilities, edge cases, test/playtest plan, phase gate evidence, task breakdown,
  and open decisions D-07..D-26. Everything not already established is PROPOSED or OPEN.
Verification and result: Documentation-only change. Cross-links checked by reading the edited files.
  No code exists, so there is nothing to run.
Unverified: Roblox platform behaviors named in the spec (listed in spec §13); competitor listing not
  re-checked; all tuning numbers are untested placeholders.
New issue / decision needed: Conflicts C-01..C-04 and decisions D-07..D-26 (spec §2.4, §11).
Next task: P0-T1/P0-T3 — owner review of GAME_DESIGN and the spec decisions needed for P1; then P0-T4
  (source-of-truth/sync decision, D-05), which blocks all code.
Claim released: yes
```

## Handoff template

```text
Task:
Agent:
Files changed:
Outcome:
Verification and result:
Unverified:
New issue / decision needed:
Next task:
Claim released: yes/no
```
