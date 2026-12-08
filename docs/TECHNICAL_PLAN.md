# Technical Plan

**Status:** Proposed foundation; implementation details depend on inspecting the actual Roblox Studio project.  
**Platform:** Roblox Studio · **Language:** Luau

## 1. Architecture goals

- Keep the server authoritative for game state, rewards, unlocks, and persistence.
- Keep the first implementation small; introduce modules where they define clear responsibilities or reusable content.
- Separate client input/presentation from server decisions.
- Use data-driven food, animal, and reaction definitions where that makes adding content cheaper.
- Support touch and keyboard/mouse without maintaining separate gameplay rules.
- Do not add a framework or package until it solves a real project need and its source/license is understood.

## 2. Logical responsibilities

| Area | Responsibilities |
|---|---|
| Shared definitions | Food/animal IDs, safe tuning values, reaction configuration, shared types; never secrets or authority |
| Client controllers | Input, aim preview, throw animation/VFX, UI, reaction presentation |
| Server gameplay services | Validate throw requests, resolve hits/reactions, check inventory/cooldowns, award currency, apply unlocks |
| Animal presentation | Reusable idle/reaction states driven by server-approved interaction results |
| Persistence service | Versioned player profile, load/save, retry and failure handling; added after the prototype proves the loop |

These are logical boundaries, not a mandate to create particular folders. The project uses Rojo (D-05, section 8). Do not assume a particular module framework.

## 3. Throw request and trust boundary

Proposed flow:

1. Client displays a local aim preview and sends only the selected food ID and bounded aim input.
2. Server checks the food is owned/available, the player is allowed to throw, the request is within rate and range limits, and the origin is plausible for that character.
3. Server simulates or validates the trajectory and resolves the hit using server-side geometry/raycasting. The client never selects the animal that was hit or reports a reward.
4. Server applies the reaction outcome and awards currency from server-owned configuration.
5. Server broadcasts the approved result; clients play synchronized visuals and UI feedback.

Do not trust client-supplied target IDs, hit results, velocity magnitude, currency, inventory, or unlock state. Validate malformed, repeated, and out-of-bounds requests. Keep remotes narrow and rate-limited.

### Throw implementation recommendation

Prototype a predictable arc that the server can resolve consistently, with client-side visual smoothing. Compare a server-owned physical projectile against a raycast/trajectory simulation during the throw-feel phase. Choose based on feel, mobile performance, and hit consistency; record the selected method in this document after owner review. Never let network ownership make an unvalidated client projectile the source of reward truth.

## 4. Content and behavior model

- Give foods stable IDs and server-owned tuning (for example, throw profile and cosmetic effect).
- Give animals stable IDs, preference rules, and named reaction outcomes.
- Keep reaction evaluation separate from animation playback so artists/designers can tune behavior without duplicating reward logic.
- Use a small explicit reaction state set for the MVP (for example: idle, noticing, pleased, surprised, miss response). Avoid unbounded per-NPC scripts or expensive pathfinding until a tested design needs it.
- Use server state for outcomes and client presentation for non-authoritative polish.

Exact fields, animations, and content counts are design decisions; do not invent a large content schema before the first prototype.

## 5. Player data and economy

- Server owns balances, owned foods, unlocked animals, and upgrade levels.
- Use a versioned save shape and a single profile/persistence boundary. Do not write on every throw; save at controlled checkpoints and on player exit, with periodic recovery appropriate to the chosen persistence implementation.
- Handle load failure and save failure explicitly. Do not start a player with a fresh profile and overwrite their existing data when a load fails.
- Make rewards and costs configurable, and add bounded validation to every economy mutation.
- Defer DataStore integration until the progression slice; verify persistence and failure behavior before public release.

## 6. Multiplayer and performance

- MVP interaction should work in a shared server only if reactions, projectiles, and UI feedback remain readable for nearby players.
- Keep projectile and NPC counts bounded. Clean up finished projectiles promptly and avoid per-frame loops per animal when event-driven updates suffice.
- Avoid PvP and client-versus-client trust paths in the first release.
- Use simple idle/reaction behavior first. Add pathfinding only for a specific approved behavior that requires navigation.
- Test with more than one player and touch input before treating multiplayer or mobile as complete.

## 7. Persistence, purchases, and platform services

- DataStoreService and MarketplaceService code must run through server-owned services.
- Developer product receipts must be processed idempotently; a purchase must not grant twice or be lost because a client closed.
- Do not implement passes, developer products, subscriptions, paid access, or random paid rewards during the first playable phase. Monetization requires owner approval after the free core loop is validated.
- Do not send purchase or player data to external services without explicit owner approval and a documented need.

## 8. Project setup decision

**Decision D-05: APPROVED 2026-12-08. The project uses Rojo, and this workspace is the source of truth for all code.**

### 8.1 Layout

The only project file is [default.project.json](../default.project.json). Do not create a second project file or layout.

| Workspace folder | Appears in Studio as | Contents |
|---|---|---|
| `src/shared/` | `ReplicatedStorage.Shared` | Shared definitions, trajectory math, remote definitions, codes. Replicated, so never authoritative or secret |
| `src/server/` | `ServerScriptService.Server` | Server services and **server-only configuration** (preferences, authoritative economy values) |
| `src/client/` | `StarterPlayer.StarterPlayerScripts.Client` | Client controllers; UI is created by client controllers until a `StarterGui` mapping is needed |

File naming follows Rojo's conventions: `Name.luau` is a ModuleScript, `Name.server.luau` a Script, and `Name.client.luau` a LocalScript. Add a container to the project file (for example `StarterGui` or `ServerStorage`) only when a task needs it, and record the change here.

### 8.2 Editing rules

- Code is edited **only in the workspace files**, never in Studio. Rojo replaces Studio-side edits inside the synced folders.
- **World geometry (D-27, APPROVED 2026-12-08).** Anything not in the project file, such as `Workspace` geometry, is built in Studio, exported as an `.rbxm` model into the workspace, and mapped through `default.project.json` so nothing important lives only in an untracked place. The export step happens after each Studio build edit and the exported file is the reviewed artifact. Hit volumes (body and feed zone) are invisible, non-colliding with players, and tagged so server code finds them without hard-coded paths.
- Sync is one-way (workspace → Studio) while `rojo serve` is running. Agents cannot see or verify Studio themselves. Every code task hands off exact Studio test steps for the owner (AGENTS.md).

### 8.3 Owner setup (one-time; **DONE 2026-12-08, P0-T6 passed**)

Rojo, a toolchain manager, and the Studio plugin were **not installed** when this was written (checked 2026-12-08). The owner has since completed the setup below; Studio showed the three mapped folders. Verify each step against the current [Rojo documentation](https://rojo.space/docs/) if the toolchain has to be reinstalled:

1. Install Rojo. Recommended: the toolchain manager [Rokit](https://github.com/rojo-rbx/rokit), then run `rokit init` and `rokit add rojo-rbx/rojo` in this folder so the Rojo version is pinned in a `rokit.toml` checked into the workspace. Alternative: the Rojo extension for VS Code, which offers to install Rojo.
2. Install the Rojo Studio plugin (for example `rojo plugin install`, or from the Creator Store).
3. In this folder, run `rojo serve`. Open a place in Studio, open the Rojo plugin, and click **Connect**.
4. **Pass condition:** Studio shows the empty folders `ReplicatedStorage.Shared`, `ServerScriptService.Server`, and `StarterPlayer.StarterPlayerScripts.Client`. Record the result in STATUS.md (task P0-T6).

### 8.4 Version control

This workspace is a git repository (**D-28, APPROVED and initialized 2026-12-08**) so every agent's change is reviewable and reversible. The owner's rule, recorded 2026-12-08: **one logical change per commit, and work happens on a branch**, because a small commit is what makes a rollback cheap and a review possible. The remote is `origin` (`https://github.com/SoSereysokbotra/roblox-game.git`).

#### Commits

- **One logical change per commit.** Never bundle unrelated work: a feature, its docs, and an unrelated cleanup are three commits. If the diff needs the word "also" in the subject, split it.
- **A commit leaves the tracked tree in a usable state.** Do not commit a half-finished module that another task depends on; park it with a smaller commit that completes one unit.
- **Subject format:** `type(scope): imperative summary`, 72 characters or fewer, no trailing period. Types: `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `chore`. Scopes: `shared`, `server`, `client`, `docs`, `repo`.
  - Good: `feat(server): add the authoritative throw service`
  - Bad: `first commit`, `update`, `stuff`, `fixed things and docs`
- **Body explains why, not what.** The diff shows what changed. Name the requirement or task ID it serves (`P1-T3`, `THR-06`, `E-05`) when one applies.
- **Never commit** secrets or API keys, generated artifacts (`sourcemap.json`, exported place files), compiler output, or files only Studio produced inside a synced folder.
- **Agent commits** end with the tool's attribution footer. The owner's own commits do not need one.
- **Never amend or rewrite a commit that has been pushed.** Correct it with a new commit.

#### Branches

- `main` is the only long-lived branch and must always sync into a Studio session without errors.
- **Feature, fix, and refactor work happens on a short-lived branch** cut from `main`, named `type/slug`, for example `feat/throw-service`, `fix/zone-check`, `docs/d20-toolchain`. Merge it back within the same task.
- A one-line correction to a single Markdown file may go straight to `main`; anything touching `src/` does not.
- **Merge with `--ff-only`** when the branch is on top of `main`, so history stays linear; otherwise squash the branch into one commit whose message follows the format above. Delete the branch after merging.
- **One branch belongs to one agent,** matching the claim in `STATUS.md`. Two agents never commit to the same branch.
- **Never** force-push, rebase, or rewrite pushed history, delete a branch with unpushed work, or change history to hide a mistake. Ask the owner first.
- **Pushing, tagging, and releases are the owner's calls.** An implementation task may commit locally; it pushes only when the owner asks.
- Keep git configuration repository-local; do not change global git settings.

### 8.5 Proposed pinned toolchain (D-20; **PROPOSAL ONLY — NOT INSTALLED**)

Asked for by the owner on 2026-12-08. Nothing below is installed or approved yet; it is the smallest pinned set that can check Luau outside Studio.

| Tool | Pinned version | What it does | Runs without Studio |
|---|---|---|---|
| `rokit` | 1.2.0 | Pins every other tool in one `rokit.toml` | n/a (installer) |
| `rojo` | 7.7.1 | Already in use for sync; also emits the sourcemap the analyzer needs | Yes |
| `selene` | 0.33.0 | Lint with the Roblox standard library | Yes |
| `stylua` | 2.6.0 | Formatting, so diffs stay reviewable | Yes |
| `luau-lsp` | 1.70.1 | Type/semantic analysis of the whole `src/` tree | Yes |
| `lune` | 0.11.2 | Runs pure-module test scripts with `Vector3` and friends available | Yes |

Proposed `rokit.toml` (committed to the workspace):

```toml
[tools]
rojo = "rojo-rbx/rojo@7.7.1"
selene = "Kampfkarren/selene@0.33.0"
stylua = "JohnnyMorganz/StyLua@2.6.0"
luau-lsp = "JohnnyMorganz/luau-lsp@1.70.1"
lune = "lune-org/lune@0.11.2"
```

Proposed checks, in this order (fastest first):

1. `stylua --check src` — formatting only.
2. `selene src` with a committed `selene.toml` containing `std = "roblox"` — lints unused variables, shadowing, wrong globals.
3. `rojo sourcemap default.project.json --output sourcemap.json` then `luau-lsp analyze --sourcemap=sourcemap.json src` — resolves `require(script.Parent.X)` and Roblox types. **The exact flags, and whether the Roblox API type definitions must be supplied separately, must be verified against the luau-lsp docs on first install and recorded here.**
4. Pure-module tests via `lune`. `TrajectoryMath`, and later `ReactionRules` and the reward math, are instance-free by design, so they can be table-tested outside Studio. `TrajectoryMath` and `FoodDefinitions` use `script.Parent` and `Vector3`, so the first implementation task needs a small loader that supplies those two globals per module; that loader is the only harness code, and no test framework dependency is proposed yet (adding one is a separate decision).

What this cannot check, and still needs Studio: anything touching Instances, remotes, physics casts, characters, or the `Workspace` geometry. Those stay manual Studio tests per spec §9, with exact steps handed off each time.

Cost if approved: one install task (toolchain + config files + the Lune loader + one table test each for `TrajectoryMath` and `ThrowService`'s validation helpers), roughly the size of a P1 task. It pays for itself at P2, where reaction and reward tables are meant to be table-tested.

Not included deliberately: no CI service, no Wally package manager (the project has no Luau package dependencies yet), and no editor-specific setup.
