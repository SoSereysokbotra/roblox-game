# Game Development Specification

**Project:** Throw Food at Animals · **Platform:** Roblox Studio · **Language:** Luau
**Document status:** DRAFT under owner review. Everything is `PROPOSED` unless it is marked `APPROVED` or `OPEN`. Owner approved D-01, D-02, D-03, D-05 (Rojo) and the D-07 prototype default on 2026-12-08 (§11).
**Owner:** Project owner (final design authority)
**Drafted:** 2026-12-08 by a planning agent (task P0-T2)

---

## 0. How agents use this document

1. Read [AGENTS.md](../AGENTS.md) and the four source documents first. This spec turns them into requirements you can build and test. It does not replace them.
2. Find your task in [STATUS.md](STATUS.md). Then find its phase in §10 and its requirement IDs in §4 and §6.
3. Build only requirements that belong to the active phase. A `PROPOSED` requirement may be built as a reversible prototype only when the active phase's owner-approved scope includes it. Do not lock in an `OPEN` item. Ask, or use the recommended default from §11 only where that section says a placeholder is acceptable.
4. Show the acceptance criteria as evidence before you call a requirement done (§9).
5. If this spec disagrees with a source document, the source document wins. Record the mismatch in `STATUS.md`. Known mismatches are in §2.4.

---

## 1. Purpose, status, and authority

### 1.1 Purpose

This spec gives future implementation agents one shared definition of how each system should behave, where the client/server boundary lies, what must be validated, and what evidence closes each roadmap phase. Without it, agents would have to guess. It keeps the owner's approved decisions separate from recommendations that still need approval.

### 1.2 Current status (from STATUS.md)

- Phase **P0 — Design alignment and project setup** is in progress.
- The workspace contains the Markdown documents, a Rojo project file (`default.project.json`), and empty `src/shared`, `src/server`, and `src/client` folders. There is no Luau source, assets, or test tooling.
- **D-05 is APPROVED: Rojo, with the workspace as the source of truth for code** (TECHNICAL_PLAN §8). The owner still has to install Rojo and confirm Studio connects (P0-T6) before P1 code can be verified.
- There is no playtest evidence. The hook, MVP, and audience are hypotheses.

### 1.3 Document authority

| Question | Authoritative source |
|---|---|
| What is true right now (phase, claims, blockers) | [STATUS.md](STATUS.md) |
| Intended player experience and design decisions D-01..D-06 | [GAME_DESIGN.md](GAME_DESIGN.md) |
| Phase order, scope, and exit gates | [ROADMAP.md](ROADMAP.md) |
| Technical boundaries | [TECHNICAL_PLAN.md](TECHNICAL_PLAN.md) |
| Requirement detail, acceptance criteria, data/edge-case behavior, test evidence, and decisions D-07 onward | **This document**, subordinate to the four above |
| Agent operating rules | [AGENTS.md](../AGENTS.md) |

When the owner decides an item, update its label wherever it appears. Update `GAME_DESIGN.md` first for D-01..D-06, then this spec. Then record the change in the change log (§14).

### 1.4 Status labels

| Label | Meaning | What an agent may do |
|---|---|---|
| `APPROVED` | Explicitly established by the owner: in STATUS.md "What is established", in AGENTS.md project rules, in the owner's 2026-12-08 brief for this spec, or as a decision recorded `APPROVED` in GAME_DESIGN §7 or §11 here | Treat as binding |
| `PROPOSED` | Recommendation from the planning documents or this spec, awaiting owner approval | Build only as reversible work inside an owner-approved phase. Do not treat it as final |
| `OPEN` | Cannot be responsibly decided from the information available | Do not decide. Use the §11 default only where that section allows a placeholder |
| `DEFERRED` | Scope marker, not an approval state: excluded from the MVP until post-MVP evidence and owner approval | Do not build |

### 1.5 Approved baseline

| ID | Established fact or rule | Source |
|---|---|---|
| A-01 | The concept is **Throw Food at Animals**, built in Roblox Studio with Luau | STATUS.md |
| A-02 | High-level loop: choose food → aim → throw → animal reaction → reward → unlock/upgrade → repeat | STATUS.md; owner brief |
| A-03 | The interaction is playful feeding. Animals are never harmed or treated as combat targets | STATUS.md; owner brief |
| A-04 | Experience goals: funny, satisfying, accessible, fair, original | Owner brief |
| A-05 | The server is authoritative for hits, inventory, currency, unlocks, and saved progress. Client-reported targets, hits, reward amounts, and ownership claims are never trusted | AGENTS.md; owner brief |
| A-06 | Input and UI must be usable on touch devices and on keyboard/mouse | AGENTS.md |
| A-07 | Prefer shared configuration and reusable behavior over one-off scripts per food or animal | AGENTS.md |
| A-08 | No publishing, purchases, or live Roblox setting changes without explicit owner authorization | AGENTS.md |
| A-09 | Monetization, trading, leaderboards, rare randomized rewards, events, and other post-MVP systems are deferred unless owner-approved docs require them (none currently do) | Owner brief; ROADMAP P6 |
| A-10 | Phases P0–P6 and their exit gates in ROADMAP.md govern scope and sequencing | AGENTS.md (ROADMAP is authoritative for phase scope) |
| A-11 | Differentiating hook: animal personalities and food preferences, plus skillful throws and expressive reactions | D-01, approved 2026-12-08 |
| A-12 | MVP scope is GAME_DESIGN §5. Sub-choices labeled with their own decision IDs (D-08 onward) stay `PROPOSED` until decided | D-02, approved 2026-12-08 |
| A-13 | Audience is casual and family-friendly. Touch and desktop are equal priorities from P1 (not mobile-first) | D-03, approved 2026-12-08 |
| A-14 | P1 builds the hold-and-release aim scheme (CTL-02/03, THR-02) as its default, with an optional drag-to-aim comparison. The final scheme is decided at the P1 gate | D-07 prototype default, approved 2026-12-08 |
| A-15 | Rojo sync; the workspace is the source of truth for code; layout per `default.project.json` and TECHNICAL_PLAN §8 | D-05, approved 2026-12-08 |

Everything else in this document, including the MVP sub-choices, the final control scheme, and all numbers, is `PROPOSED` or `OPEN`.

### 1.6 Audience assumptions (`APPROVED` direction, D-03; details below remain unknown)

- Casual Roblox players who want a funny, low-pressure interaction and collection game. The tone is family-friendly.
- Touch and keyboard/mouse are both first-class from the first prototype (C-03 resolved 2026-12-08: not mobile-first).
- **Not known:** age segment, session length, market size, device mix, retention expectations. This spec invents none of them. Early playtests and, later, analytics (D-23) supply evidence.

### 1.7 Design pillars

| Pillar | Meaning for implementation | Status |
|---|---|---|
| **A good throw feels good** | Clear aim preview, immediate release response, readable flight, satisfying contact | `PROPOSED` (supports A-04 "satisfying") |
| **Animals have character** | Each animal's personality and reactions are recognizable from a distance and always harmless | `PROPOSED` (supports A-03, A-04 "funny") |
| **Players understand the reward** | Every payout explains itself; the next goal is always visible | `PROPOSED` (supports A-04 "fair") |
| **Simple first, expandable later** | New food or animal = new definition entry, not new system code | `APPROVED` principle (A-07); details `PROPOSED` |
| **Fair play** | Free progression; no paid advantages in the MVP | `APPROVED` for MVP scope (A-09); long-term policy `PROPOSED` |

---

## 2. Core loop and proposed MVP

### 2.1 Core loop (`APPROVED` loop A-02; step details `PROPOSED`)

| Step | Player does / sees | Authority | First phase |
|---|---|---|---|
| Choose food | Selects one owned food; it shows in hand and in the selector | Server records the equipped food; client shows it | P1 (one food), P2 (three) |
| Aim | Holds the throw input; an arc and landing marker preview the throw | Client only (cosmetic) | P1 |
| Throw | Releases; the throw animates at once; the client sends only aim input | Server validates and launches | P1 |
| Animal reaction | Food reaches an animal (or doesn't); the animal reacts according to personality, preference, and throw quality | Server resolves the outcome; clients present it | P1 (hit/miss), P2 (reactions) |
| Reward | Coins with a visible breakdown; first-time discoveries are announced | Server computes and grants | P3 |
| Unlock / upgrade | Spends coins on the throw upgrade or the animal unlock; progress toward the next goal is visible | Server validates and applies | P3 |
| Repeat | Tries another food or animal to discover preferences | — | — |

The differentiating hook is `APPROVED` (D-01, 2026-12-08). It gives two kinds of mastery: **learn the animal** (preferences and personality) and **make the throw** (aim and timing). Throw distance and reaching new areas are deliberately *not* the main progression axis, because that closely follows the competitor's public description (GAME_DESIGN §2).

### 2.2 MVP scope (`APPROVED` at GAME_DESIGN §5 level, D-02; rows that cite D-08 onward remain `PROPOSED`)

| In scope | Why |
|---|---|
| One compact habitat with a player viewing area and animal enclosures | Smallest space that tests the interaction; keeps distances and sightlines controlled |
| Three animals with distinct silhouettes and personalities; the third is the unlock (D-09) | Enough to test whether preferences and personalities create replay |
| Three foods with readable throw differences, all owned from the start (D-10) | Food choice drives discovery immediately |
| One aim-and-throw scheme that works on desktop and touch | The core feel must work on both device types (A-06) |
| Throw quality (Miss / Near miss / Hit / Great) and a small reaction set | Gives skill expression and readable outcomes |
| Server-awarded coins with a visible breakdown and a one-time discovery bonus | Players understand the reward |
| A discovery journal of each animal's preferences | Makes "learn the animal" visible and persistent |
| One throw upgrade (Quick Toss, D-13) and one animal unlock (D-14) | Exactly the progression GAME_DESIGN §5 proposes |
| Versioned persistence before any public release | GAME_DESIGN §5; ROADMAP P4 |
| A small shared server once the core interaction is reliable; no PvP | D-06 |
| Light, non-blocking onboarding | First throw must be understandable without a tutorial wall |

### 2.3 Out of scope for the MVP (`DEFERRED` unless noted)

| Item | Reason |
|---|---|
| Monetization of any kind (passes, developer products, subscriptions, paid currency) | A-09; TECHNICAL_PLAN §7. The free loop must be validated first |
| Randomized rewards (paid or free "rare" drops, eggs, spins) | A-09; fairness and clarity |
| Trading, leaderboards, rebirth/prestige, daily streaks, limited events | A-09; GAME_DESIGN §5; ROADMAP P6 |
| Additional habitats or worlds; range-gated "new areas" | Scope; too similar to the competitor |
| Large animal or food rosters | Prove the hook with three animals and three foods first |
| Consumable food stock or buying ammo (D-08) | Adds grind and mirrors the competitor's "buy better food" loop |
| Animal pathfinding, taming, or following the player | Cost and complexity; TECHNICAL_PLAN §6 |
| PvP, food hitting players, player-to-player griefing paths | A-03; D-06 |
| Gamepad/console tuning (D-22) | Not requested; the input contract stays extendable |
| Custom chat, friends, or party systems | Roblox defaults suffice for the MVP |
| External analytics or services that receive player data | TECHNICAL_PLAN §7; needs owner approval |

### 2.4 Known document conflicts and ambiguities (owner decision needed)

These are recorded, not resolved. This spec follows the recommended reading until the owner decides.

| ID | Conflict | Recommended reading | Needed by |
|---|---|---|---|
| C-01 | TECHNICAL_PLAN §5 says "Defer DataStore integration until the progression slice" (P3?). ROADMAP puts persistence in P4 | Follow ROADMAP, which is authoritative for phase scope: P3 builds the profile shape in memory; DataStore integration happens in P4 | Start of P3 |
| C-02 | ROADMAP lists "food inventory/selection" in P3, but the P2 exit gate needs three foods and legible preference matches, which require food selection | P2 builds minimal selection across all MVP foods without ownership checks; P3 adds server-owned ownership | Start of P2 |
| C-03 | STATUS.md summarized D-03 as "mobile-first as proposed". GAME_DESIGN D-03 says "design for touch and desktop from the first prototype" | **RESOLVED 2026-12-08:** owner approved D-03; touch and desktop are equal priorities from P1 | — |
| C-04 | GAME_DESIGN §5 lists "Three animals" and "one animal unlock". It is unclear whether the unlock is one of the three or a fourth | Three animals in total; two start available and the third is unlocked (D-09) | Start of P2 |

---

## 3. Requirement conventions

**Format.** Each requirement has a stable ID, a short title, a status, a roadmap phase, a statement, and acceptance criteria. The phase is where the requirement is first built; later phases may harden it. IDs are never reused. If a requirement is dropped, mark it `REJECTED` and keep it in place.

| Prefix | Area | Prefix | Area |
|---|---|---|---|
| CTL | Controls (desktop and touch) | MP | Multiplayer |
| THR | Aiming, throwing, resolution, quality | UI | HUD, menus, onboarding |
| FBK | Player feedback | SAVE | Persistence |
| FOOD | Food definitions, selection, ownership | SEC | Security and trust boundary |
| ANI | Animal personalities, preferences, reactions | PERF | Performance and cleanup |
| ECO | Currency and rewards | TST | Test cases (§9) |
| PRG | Upgrades, unlocks, discovery, progression | HAB | Habitat |

Numbers in requirements refer to named tuning values in §5. Never hard-code them in logic.

---

## 4. Gameplay requirements

### 4.1 Controls (CTL)

**CTL-01 · One aim contract for every input scheme**: `PROPOSED` · P1
Every input scheme (mouse, touch, and later gamepad) converts player input into the same normalized aim: a **horizontal aim direction** and a **power value from 0 to 1**. Gameplay rules, preview math, and server validation do not depend on the input device.
- *Given* a desktop player and a touch player aiming in the same direction with the same power, *when* both release, *then* the server computes identical launches apart from their different origins.
- Adding a new input scheme requires no change to server code.

**CTL-02 · Desktop throw**: `APPROVED` as P1 prototype default (D-07); final at P1 gate · P1
Hold the primary mouse button to start aiming. The aim direction follows the cursor's horizontal bearing from the character, and power charges while the button is held (THR-02). Release to throw. Keys 1–3 select food slots (P2). The secondary mouse button is not used, because Roblox's default camera uses it for rotation (verify in the chosen camera mode).
- *Given* a desktop player with a food equipped, *when* they hold, move the cursor, and release, *then* exactly one throw request is sent in the previewed direction.
- *Given* the cursor is over a UI button, *when* the player clicks, *then* the button responds and no aim starts.

**CTL-03 · Touch throw**: `APPROVED` as P1 prototype default (D-07); final at P1 gate · P1
An on-screen **Throw** button in the right-thumb zone. Holding it starts aiming, with the initial direction set by the camera's facing. Dragging the thumb sideways while holding steers the direction. Releasing throws. The left-side movement control keeps working while aiming.
- *Given* a touch device, *when* the player holds Throw, drags, and releases, *then* exactly one throw request is sent in the previewed direction.
- *Given* the player is aiming, *when* they move with the left thumb, *then* the character moves and the preview updates.
- The Throw button does not overlap Roblox's default jump or movement controls on the smallest test device (UI-02).

**CTL-04 · Cancel aim**: `PROPOSED` · P1
On desktop, a cancel key (placeholder: Q, to be confirmed in the D-07 playtest) cancels the aim. On touch, dragging back onto a visible cancel zone and releasing cancels. Cancelling sends nothing to the server and starts no cooldown.
- *Given* the player is aiming, *when* they cancel, *then* the preview disappears, no request is sent, and they can aim again immediately.

**CTL-05 · Device parity**: `PROPOSED` · P1
Touch and desktop players have the same power curve, preview, cooldown, and achievable outcomes. No device gets a hidden accuracy advantage.
- During P1 playtests, testers on each device type hit the near test target at a comparable rate. Record the rates (§9.3). A large gap is a P1 blocker.

**CTL-06 · Aiming is never blocked by the camera**: `PROPOSED` · P1
In the default camera, the character and the full arc to the farthest animal stay visible, or the preview shows a clear landing marker when part of the arc is off screen.
- *Given* the farthest animal in the habitat, *when* a player aims at it from anywhere in the viewing area, *then* the landing marker is visible on screen on both devices.

**CTL-07 · Gamepad**: `OPEN` (D-22) · not MVP
Do not build. CTL-01 keeps it possible later.

### 4.2 Aiming, throwing, resolution, and quality (THR)

**THR-01 · Aim preview**: `PROPOSED` · P1
While aiming, the client draws the predicted arc and a landing marker. It uses the **same shared trajectory calculation** and food throw profile as the server (§6.7). The preview is cosmetic and is never sent to the server.
- *Given* a stationary target and no obstruction, *when* the player releases with the marker on the target, *then* the server reports contact with that target at least 95% of the time in a 20-throw test (tolerance named `PreviewMatchRate`).

**THR-02 · Power charge**: `APPROVED` as P1 prototype default (D-07); charge speed and assist `PROPOSED` (D-21) · P1
Holding the throw input charges power. Power moves back and forth between the food's minimum and maximum over the food's `ChargePeriod`, so the player times the release while watching the landing marker. The charge speed is a tuning value, which makes a slower assist mode possible (D-21).
- *Given* any hold duration, *when* the player releases, *then* power is between 0 and 1 and the preview matches the thrown arc.

**THR-03 · One request per release, with a cooldown**: `PROPOSED` · P1
Each release sends at most one throw request. The client shows the cooldown and does not send requests during it. The server enforces the cooldown on its own clock (SEC-03).
- *Given* the player is in cooldown, *when* they press throw, *then* no request is sent and the cooldown indicator pulses.

**THR-04 · Server validation of throw requests**: `APPROVED` principle (A-05); checklist `PROPOSED` · P1
The server applies every check in §6.6 before accepting a throw. A rejected request changes no state, except rate-limit counters.
- See TST-SEC cases. Each malformed, unauthorized, repeated, or out-of-bounds request is rejected with a reason code and grants nothing.

**THR-05 · Server-computed launch**: `PROPOSED` (D-04) · P1
The server computes the launch: **origin** from the thrower's character (a fixed hand offset from the root part), **launch speed** from the food's speed range and the validated power, **launch angle** fixed per food, and **gravity** per food. The client never supplies origin, speed, angle, target, or velocity.
- *Given* a request with power 1, *when* it is accepted, *then* the launch speed equals the food's maximum and the server ignores any extra fields in the payload.

**THR-06 · Server-resolved flight**: `PROPOSED` (D-04) · P1
The server advances each accepted throw along its arc in fixed sub-steps and shape-casts (or raycasts) each segment against animal hit volumes and the environment. The first contact ends the flight. A flight that reaches `MaxFlightTime` ends as a miss. Animal positions used for hit tests are the server's.
- *Given* two identical requests with the same animal state, *when* they resolve, *then* the outcomes match.
- *Given* food passes through a player's character, *when* it is resolved, *then* the player is ignored (MP-02).

**THR-07 · Outcome categories and throw quality**: `PROPOSED` · P1 (P2 adds animal zones)
Each throw resolves to exactly one outcome:

| Outcome | Server condition | Grants reward? |
|---|---|---|
| `GREAT` | First contact is an animal's **feed zone** (a small volume near the mouth or head) | Yes (×`GreatMultiplier`) |
| `HIT` | First contact is the animal's **body volume** | Yes |
| `NEAR_MISS` | Contact is the environment within `NearMissRadius` of an animal's body volume | No |
| `MISS` | Any other ending, including a timeout | No |

- Hit volumes are invisible, server-defined, and slightly more generous than the visible model. They are not the rendered mesh.
- In P1 a single test target has both zones.

**THR-08 · Misses are gentle**: `PROPOSED` · P1 (P2 adds animal reactions)
A miss grants nothing and never penalizes the player (no coin loss, no extra cooldown). It always gives light feedback: a landing splat and sound. A `NEAR_MISS` also makes the nearest animal notice the food (ANI-04).
- *Given* a miss, *when* it resolves, *then* the balance is unchanged and a landing effect appears where the server resolved the miss.

**THR-09 · Client presentation and reconciliation**: `PROPOSED` · P1
On release, the client immediately plays the throw animation and a **visual-only** projectile along the predicted arc. When the server's launch arrives (§6.3), the client blends the visual onto the server's origin if they differ. The impact and the animal reaction play **only when the server's result arrives**. If the visual lands first, the food lingers at the landing point until the result arrives. If the server rejects the throw, the visual fizzles out (FBK-04).
- *Given* 200 ms of simulated latency, *when* the player throws, *then* the throw animation starts in the same frame as release, and no reaction plays before the server confirms it.

**THR-10 · Throw-method comparison**: `PROPOSED` (D-04) · P1
P1 builds the simulated arc (THR-05/06) as the primary method. It may compare it with a **server-owned physical projectile**, as TECHNICAL_PLAN §3 suggests, in a separate spike that is not merged. The choice, the evidence (feel, hit consistency, mobile performance), and the owner's decision go in TECHNICAL_PLAN §3. An unvalidated client-owned projectile is never the source of truth.

### 4.3 Player feedback (FBK)

**FBK-01 · Release feels instant**: `PROPOSED` · P1. The throw animation and sound start in the same frame as release. The server is not awaited.
**FBK-02 · Outcomes look different**: `PROPOSED` · P1. Each outcome has a distinct effect, sound, and short text or icon cue: Great ("Great!" plus sparkle), Hit (munch), Near miss (the animal turns), Miss (splat). Color is never the only cue (UI-08).
**FBK-03 · Rewards explain themselves**: `PROPOSED` · P3. The thrower sees a popup with the amount and its parts, for example `+12 = 4 base × Great ×1.5 × Favorite ×2`, plus a separate "New discovery!" banner when applicable. Only the thrower sees their reward.
**FBK-04 · Rejected throws fail softly**: `PROPOSED` · P1. A fizzle effect with a short reason where it helps the player ("Too fast!", "Can't throw from here"). Exploit-style rejections show nothing special.
**FBK-05 · Audio has visual twins**: `PROPOSED` · P2. Every gameplay-relevant sound has a visual equivalent, so players without sound miss nothing.

### 4.4 Food (FOOD)

**FOOD-01 · Foods are data definitions**: `APPROVED` principle (A-07); fields `PROPOSED` · P1
Each food is one definition entry with a stable ID, display name, icon, and throw profile (`MinSpeed`, `MaxSpeed`, `LaunchAngle`, `GravityScale`, `ProjectileRadius`, `Cooldown`, `ChargePeriod`) plus visual and audio references. No food gets its own script.
- Adding a fourth placeholder food in a test build needs only a new definition entry and its assets. No system code changes.

**FOOD-02 · Three readable MVP foods**: `PROPOSED` (D-12 for identities) · P2
Three foods with distinct throw profiles that players can recognize: **Light** (fast, flat, short cooldown), **Standard** (balanced), and **Heavy** (slow, high arc, larger radius, longer cooldown). Final food identities are `OPEN` (D-12). P1 uses only the Standard profile with placeholder art.
- *Given* a new tester, *when* asked after 5 minutes how the foods differ, *then* they can describe at least one throwing difference unprompted (§9.3).

**FOOD-03 · Selection and equip**: `PROPOSED` · P2 (minimal, C-02), P3 (ownership-checked)
The player equips one food at a time through the selector (UI-03) or keys 1–3. The equip request names a food ID. The server checks ownership (from P3 on) and records the equipped food. Switching food during an aim cancels the aim.
- *Given* the player switches food, *when* they throw immediately afterwards, *then* the server uses its recorded equipped food. A request naming a different food is rejected (`FOOD_MISMATCH`).

**FOOD-04 · Ownership model**: `PROPOSED` (D-08, D-10) · P3
Ownership is a server-owned set of food IDs. Owned foods can be thrown without limit; there is no consumable stock. All three MVP foods are owned from the first session. The ownership system exists so that later foods can be unlocks.
- *Given* a player who does not own food X (forced in a test), *when* they request to equip or throw X, *then* the request is rejected and no state changes.

**FOOD-05 · Food readability**: `PROPOSED` · P2. Each food is recognizable in hand, in flight, and in the selector at play distance on the smallest test phone.

### 4.5 Animals: personalities, preferences, reactions (ANI)

**ANI-01 · Animals are data definitions**: `APPROVED` principle (A-07); fields `PROPOSED` · P2
Each animal is one definition entry with a stable ID, display name, model and animation references, personality profile (ANI-02), hit volume sizes (body and feed zone), `BaseReward`, unlock requirement (PRG-04), and home waypoints. Its **preference table is a server-only definition** (SEC-04). No animal gets its own script.
- Adding a placeholder fourth animal in a test build needs only a definition entry, a model that follows the asset contract (§10.2 P2-T6), and waypoints.

**ANI-02 · Personality is a parameter set**: `PROPOSED` (D-12) · P2
A personality is a reusable profile, not code. It contains movement style (mostly stationary, slow wander, or skittish), move speed, pause range, how it notices food (approaches or backs away), reaction intensity, and which animation set it uses. Three proposed archetypes:

| Archetype | Behavior | Gameplay role | Default availability |
|---|---|---|---|
| **Eager** | Large, slow, wanders toward the fence and leans in when food lands nearby | Easy first target used in onboarding | Available at start |
| **Dramatic** | Medium size, exaggerated reactions: huge celebration for its favorite, theatrical (harmless) refusal for disliked food | Makes preferences very legible | Available at start |
| **Shy** | Small, moves between distant spots and backs off briefly after a near miss | Skill target; highest base reward | The unlock (D-09, D-14) |

- *Given* three testers who watch the animals for 60 seconds without feeding them, *when* asked, *then* each can describe at least two animals' behavior differently (P2 gate).

**ANI-03 · Preference model**: `PROPOSED` (D-11) · P2
Each animal rates each food on one of three levels: **Favorite**, **Okay**, or **Not a fan**. In the MVP, each animal has exactly one Favorite and each food is exactly one animal's Favorite, so every food matters to someone. "Not a fan" still pays a reduced reward (ECO-02), so experimenting is never punished.
- The server derives preference from the server-only table. The client learns it only from resolved reactions and its own discovery record.

**ANI-04 · Reaction state set**: `PROPOSED` · P2

| State | Triggered by | Authority | Presentation intent |
|---|---|---|---|
| `Idle` | Default | Server | Personality idle and movement |
| `Aimed-at` | The local player's preview lands near this animal | **Client-only cosmetic**, local player only | Ears up or head turn |
| `Noticing` | A `NEAR_MISS` resolves near this animal | Server | Looks at the food or sniffs. Shy backs off briefly |
| `Eating` | `HIT` or `GREAT` with an Okay food | Server | Happy munch |
| `Delighted` | `HIT` or `GREAT` with a Favorite food | Server | Big, distinctive celebration, bigger on `GREAT` |
| `Not-a-fan` | `HIT` or `GREAT` with a Not-a-fan food | Server | Comedic, harmless refusal (puts it down, turns up its nose) |
| `Not-yet-friends` | Contact with an animal the thrower hasn't unlocked | Server (per throw result) | Curious sniff, no eating; hint to unlock |

- *Given* each combination of outcome and preference, *when* it resolves, *then* the state shown matches this table on every client.

**ANI-05 · Reaction evaluation is separate from playback**: `APPROVED` principle (A-07); design `PROPOSED` · P2
A pure server function maps (outcome, quality, preference, unlocked-for-thrower) to (reaction state, intensity). Clients map the reaction state to animations and effects through presentation configuration. Designers can change animations without touching reward logic, and the reverse.
- Changing the animation used for `Delighted` changes no server module.

**ANI-06 · Overlapping reactions**: `PROPOSED` · P2 (hardened P4)
An animal plays one full reaction at a time for `ReactionLockTime`. New contacts during that window are still **resolved and rewarded individually**, but their presentation is a short "nom" overlay. A higher-priority state (Delighted > Not-a-fan > Eating > Noticing) interrupts a lower one.
- *Given* two players' food reaches the same animal within 0.2 s, *when* both resolve, *then* both throwers get their own correct reward and every client sees a coherent reaction with no flicker or stuck state.

**ANI-07 · Harmless presentation**: `APPROVED` principle (A-03); specifics `PROPOSED` · P1 onward
Contact always reads as an animal **receiving** food: catching, sniffing, or munching. There is no knockback, flinch from impact, injury, fear, damage numbers, or ragdoll. Food that lands on an animal's body is presented as a catch or a drop near it. Refusals are comedic and never distressed.
- An owner review of every reaction is part of the P2 gate.

**ANI-08 · Simple server-driven movement**: `PROPOSED` · P2
Animals move between predefined waypoints inside their enclosure at personality speeds. There is no pathfinding (TECHNICAL_PLAN §6). The server owns the positions used for hit tests. Clients may smooth the visuals. Movement is slow enough that the visible and server positions stay within the hit-volume margin under normal latency.
- *Given* 200 ms of simulated latency, *when* a tester lands the visible marker on a moving animal, *then* the hit is confirmed in at least 90% of 20 trials (`MovingTargetMatchRate`). If not, slow the movement or enlarge the margin before going further.

**ANI-09 · Readable at a distance**: `PROPOSED` · P2. Each animal is distinguishable by silhouette and behavior from the farthest point of the viewing area on the smallest test phone.

### 4.6 Rewards, currency, upgrades, unlocks, progression (ECO, PRG)

**ECO-01 · Server-owned coins**: `APPROVED` principle (A-05); details `PROPOSED` · P3
Coins are a non-negative integer owned by the server. The client receives read-only updates. There is one currency in the MVP.
- No remote accepts a coin amount from the client.

**ECO-02 · Reward formula (server-only)**: `PROPOSED` · P3
`reward = max(MinReward, round(BaseReward(animal) × QualityMultiplier × PreferenceMultiplier))` for `HIT`/`GREAT` on an unlocked animal. Anything else pays 0. All values come from server configuration (§5). Display copies of the values may be replicated for UI explanation only.
- *Given* each combination in a table test (3 animals × 3 preferences × 2 qualities), *when* computed, *then* each result matches the expected value.

**ECO-03 · Exactly-once payout**: `APPROVED` principle (A-05); mechanism `PROPOSED` · P3
Each accepted throw has a server-generated `throwId` and pays at most once, at resolution. Resolution removes the throw from the in-flight table before any payout, so a repeated resolution path cannot pay twice.
- *Given* any sequence of duplicate, replayed, or racing requests, *when* they are processed, *then* total payout ≤ number of accepted throws × the maximum single reward, and each `throwId` appears in at most one payout log entry.

**ECO-04 · Discovery bonus**: `PROPOSED` · P3
The first time a player resolves a `HIT`/`GREAT` with a given (animal, food) pair, the server records the discovery (PRG-01) and grants `DiscoveryBonus` once.
- *Given* a pair is already discovered, *when* it is fed again, *then* no bonus is granted, including after a rejoin (P4).

**ECO-05 · Single mutation path**: `PROPOSED` · P3
All changes to coins, ownership, upgrades, unlocks, and discoveries go through one server module. Each change has a reason code (`THROW_REWARD`, `DISCOVERY`, `PURCHASE_UPGRADE`, `UNLOCK_ANIMAL`, `MIGRATION`). The module rejects negative balances, unknown IDs, and level overflow, and it never yields between check and write.
- A code review confirms that no other module writes these fields.

**PRG-01 · Discovery journal**: `PROPOSED` · P2 (in memory), P3 (UI), P4 (saved)
The server records which (animal, food) pairs this player has discovered and at what preference level. The journal shows discovered entries and leaves undiscovered ones as "?". Watching another player's reaction does **not** count as a discovery (MP-07).
- *Given* a new discovery, *when* the throw resolves, *then* the journal updates within the same result message.

**PRG-02 · One throw upgrade, Quick Toss**: `PROPOSED` (D-13) · P3
Quick Toss reduces the throw cooldown over `QuickTossLevels` levels with rising costs. It does not change accuracy, range, or the size of hit zones, so skill keeps mattering. A range upgrade is deliberately not the MVP upgrade (§2.1).
- *Given* Quick Toss level N, *when* the server enforces the cooldown, *then* it uses the level-N value.

**PRG-03 · Safe purchase flow**: `APPROVED` principle (A-05); flow `PROPOSED` · P3
The purchase request names `upgradeId` and the client's **expected current level**. The server rejects the request if the level differs, the upgrade is at its maximum, the player cannot afford it, or the profile isn't loaded. Otherwise it deducts the cost and applies the level as one non-yielding mutation.
- *Given* a double-click sends two identical purchase requests, *when* both are processed, *then* exactly one purchase succeeds and coins are deducted once.

**PRG-04 · One animal unlock**: `PROPOSED` (D-14) · P3
The third (Shy) animal unlocks when the player **has discovered the Favorite of both starting animals** and pays `UnlockCost`. The server checks both conditions. The UI shows both conditions and progress toward each.
- *Given* the player has the coins but not the discoveries, *when* they request the unlock, *then* it is rejected with `REQUIREMENT_NOT_MET` and no coins are deducted.
- *Given* an already unlocked animal, *when* unlock is requested, *then* nothing happens and no coins are charged.

**PRG-05 · Locked animal in a shared habitat**: `PROPOSED` (D-15) · P3
The locked animal is physically present and visible to everyone. When a player who has not unlocked it reaches it with food, they get `Not-yet-friends`, no reward, and an unlock hint. Players who have unlocked it get normal reactions. Hit resolution is the same for everyone. Only the evaluation differs.

**PRG-06 · Next goal always visible**: `PROPOSED` · P3. The HUD always shows the next affordable or most-progressed goal, with current progress ("Quick Toss II: 80/150 coins").
**PRG-07 · Free, complete MVP progression**: `APPROVED` (A-09) · P3. Every MVP goal can be reached through play alone. No purchase prompts exist in the MVP.
**PRG-08 · Pacing target**: `PROPOSED` · P3. A new player who plays normally reaches the animal unlock in roughly `FirstUnlockTarget` minutes. Measure in playtests and tune §5 values, not the formulas.

### 4.7 Habitat (HAB)

**HAB-01 · One compact habitat**: `PROPOSED` · P2 (greybox in P1)
The habitat has a player **viewing area** (spawn plus throw zone) and fenced **enclosures** at near, mid, and far distances from it. Players spawn facing the Eager animal. Theme and art direction are `OPEN` (D-12).

**HAB-02 · Throw zone and enclosure boundaries**: `PROPOSED` (D-25) · P1
Players can throw from anywhere in the viewing area. They cannot enter enclosures, which are blocked by collision. The server rejects throws whose origin is outside the throw-zone volume (SEC-02), because character position is client-influenced in Roblox.
- *Given* a character moved into an enclosure (forced in a test), *when* it throws, *then* the throw is rejected with `OUT_OF_ZONE`.

**HAB-03 · Reachability**: `PROPOSED` · P2. Every MVP animal's home area is reachable at maximum power by every MVP food from the front of the viewing area at upgrade level 0. Range is never what gates content.
**HAB-04 · Clear sightlines and landing surfaces**: `PROPOSED` · P2. Decorations never hide an animal's feed zone from the viewing area. Landing surfaces produce readable splats that clean up automatically (PERF-03).
**HAB-05 · P1 greybox**: `PROPOSED` · P1. A plain test space with a viewing area, one test target with body and feed-zone volumes at a fixed distance, a moving variant, and obstacles for miss tests. **Approved constraint 2026-12-08:** greybox targets sit roughly 20–50 studs from the throw zone, inside the Standard profile's reach.

### 4.8 Multiplayer (MP)

**MP-01 · Shared habitat, independent rewards**: `PROPOSED` (D-06) · P4 (single-player through P3)
All players in a server share the same animals. Each player's throws, rewards, discoveries, and unlocks are their own.
**MP-02 · No PvP**: `APPROVED` principle (A-03); mechanism `PROPOSED` · P1
Food ignores all player characters (collision group or query filter). No mechanic lets a player hit, block, or take anything from another player. Players cannot enter enclosures to body-block animals.
**MP-03 · Others' throws are visible but quieter**: `PROPOSED` · P4. Clients render other players' arcs and reactions with reduced effects. Only the local player sees aim previews and reward popups.
**MP-04 · Simultaneous throws**: `PROPOSED` · P4. Throws resolve independently in server order. ANI-06 governs presentation and ECO-03 governs payouts.
**MP-05 · Late join**: `PROPOSED` · P4. A joining player sees the animals' current state and positions. Past throws are not replayed. Events about objects the client hasn't loaded yet are ignored safely (verify behavior if StreamingEnabled is on).
**MP-06 · Server capacity**: `OPEN` (D-19) · P4. Set the maximum player count from P4 performance evidence.
**MP-07 · Learning by watching**: `PROPOSED` · P4. Players can see other players' reactions, including Delighted, and so can learn preferences socially. The discovery record and bonus count only the player's own throws.

### 4.9 UI and onboarding (UI)

**UI-01 · HUD**: `PROPOSED` · P1–P3. P1: throw button (touch) and cooldown. P2: food selector. P3: coin balance, next goal, journal and shop buttons. Nothing covers the center of the play view.
**UI-02 · Touch layout**: `PROPOSED` · P1. Touch targets stay large enough for a thumb on the smallest test phone (a design heuristic of roughly 44 pt, to be confirmed in playtest; not a Roblox rule). Elements sit inside the screen's safe area and do not overlap Roblox's default touch controls. Checked in portrait and landscape only if the owner wants both (verify Roblox orientation settings).
**UI-03 · Food selector**: `PROPOSED` · P2. Three slots showing icon, name, and equipped state. Selectable by tap, click, or keys 1–3. Unowned foods (future) show a lock.
**UI-04 · Journal**: `PROPOSED` · P3. One card per animal: personality blurb, discovered foods with preference icons, "?" for the rest, and a lock state with unlock conditions for locked animals.
**UI-05 · Shop panel (upgrade and unlock)**: `PROPOSED` · P3. Shows each cost, current level, and why it is unavailable. The buy button is disabled until the server confirms the purchase. A reachable in-world sign may open the same panel.
**UI-06 · First-session onboarding**: `PROPOSED` · P3 (polish P5)
Short contextual prompts that never block play: (1) "Hold to aim, release to throw", shown on the device-appropriate control. (2) After the first hit: "Animals have favorites. Try another food!" (3) After the first discovery: the journal button pulses. (4) Show the first goal. Each prompt hides once its action is done. Progress flags are owned by the server and are only advanced by observed events such as first accepted throw, first hit, or first discovery. The client may only report "prompt dismissed".
- *Given* a tester with no instructions, *when* they join, *then* they make a throw within `TimeToFirstThrowTarget` seconds (§9.3).
**UI-07 · Onboarding persistence**: `PROPOSED` · P4. Completed onboarding flags are saved, so returning players don't see the prompts again.
**UI-08 · Readability and accessibility**: `PROPOSED` · P2–P5. Never use color alone (pair it with icons or text). Keep text legible on the smallest test phone. Pair sounds with visuals (FBK-05). Offer an optional slower charge assist (D-21) if playtests show timing frustration.
**UI-09 · Data-state messaging**: `PROPOSED` · P4. Show a "Loading your progress…" state until the profile loads. Show a persistent, plain-language banner if progress can't be loaded or saved (SAVE-03, SAVE-05).

### 4.10 Saving and loading (SAVE)

Persistence is built in **P4** (C-01). Through P1–P3, all progress lives in memory and is **explicitly temporary** (SAVE-09).

**SAVE-01 · Versioned profile**: `PROPOSED` · P4. One profile per player with `SchemaVersion` and the fields in §7.2. One server module owns it (TECHNICAL_PLAN §5).
**SAVE-02 · Load before economy**: `PROPOSED` · P4. The profile loads on join. Until it loads, the player can throw for fun (reactions play) but gets no rewards, purchases, or discoveries, and UI-09 shows the loading state.
**SAVE-03 · Load failure never overwrites**: `APPROVED` principle (TECHNICAL_PLAN §5, ROADMAP P4 gate); policy `PROPOSED` (D-17) · P4. Retry `LoadRetries` times with backoff. If loading still fails, the session is marked **non-saving**: the player may keep playing, a persistent banner explains that this session won't be saved and suggests rejoining, and **no write to their stored profile happens for the rest of the session**.
- *Given* a simulated load failure, *when* the player plays and leaves, *then* their stored profile is byte-for-byte unchanged.
**SAVE-04 · Controlled save points**: `PROPOSED` · P4. The profile is saved when it has changed, every `AutosaveInterval`, right after an unlock or upgrade purchase, when the player leaves, and on server shutdown. It is never saved on every throw. All writes respect current DataStore request budgets (check the Roblox documentation; the limits are not verified here).
**SAVE-05 · Save failure handling**: `PROPOSED` · P4. Retry with backoff, keep the in-memory profile and its "changed" flag, and never mark it saved unless the write succeeded. On leave or shutdown, attempt the final save within the shutdown window. Log every failure.
**SAVE-06 · Concurrent sessions and rejoin**: `PROPOSED` (D-18) · P4. A session lock (or an equivalent vetted mechanism) stops two servers from writing one profile. A quick rejoin to another server waits for or takes over a stale lock rather than loading old data.
- *Given* a player leaves server A and joins server B within seconds, *when* B loads, *then* B sees A's final save, and A cannot overwrite it afterwards.
**SAVE-07 · Migration and sanitization**: `PROPOSED` · P4. Migrations run step by step from older versions. Unknown food or animal IDs are **kept** in storage but ignored in gameplay. Out-of-range values are clamped and logged. A profile from a *newer* schema version is treated as non-saving for that session (SAVE-03), never downgraded.
**SAVE-08 · Test data isolation**: `PROPOSED` · P4. Studio and test sessions use a separate data store name or scope from production. Studio testing needs API access enabled in the place settings (verify in current Studio). Changing live settings requires the owner (A-08).
**SAVE-09 · Temporary progress is labeled**: `PROPOSED` · P1–P3. Builds before P4 show no "saved" messaging. STATUS.md records that progress is not persistent.

---

## 5. Starting tuning values (`PROPOSED`, placeholders)

These are first-pass values for building and playtesting. They are not balance decisions. They live in shared or server configuration, never in logic. Tune them in playtests and record changes here.

| Name | Starting value | Notes |
|---|---|---|
| `MinSpeed` (Standard) | 55 studs/s | **APPROVED 2026-12-08 as a P1 placeholder**, built in `FoodDefinitions` (55–100 studs/s at 40° gives a ~15–55 stud reach). Light/Heavy values are set in P2 (FOOD-02, D-12) |
| `MaxSpeed` (Standard) | 100 studs/s | **APPROVED 2026-12-08 as a P1 placeholder**; see `MinSpeed` |
| `ProjectileRadius` (Standard) | 0.6 studs | **APPROVED 2026-12-08 as a P1 placeholder**; the flight shape-cast and preview use it |
| `Cooldown` (Light / Standard / Heavy) | 0.6 s / 0.8 s / 1.1 s | Server-enforced; Quick Toss reduces these |
| `ChargePeriod` (full back-and-forth cycle) | 1.6 s (Standard) | Slower in assist mode (D-21) |
| `LaunchAngle` (Light / Standard / Heavy) | 30° / 40° / 55° | Fixed per food |
| `MaxFlightTime` | 4 s | Flight ends as `MISS` |
| `NearMissRadius` | 4 studs from the body volume | Feedback only |
| `ServerTimingGrace` | 50 ms | Allowed timing tolerance on cooldown checks |
| Throw request rate limit | Bucket of 3, refills 2/s | On top of the cooldown |
| Other request rate limit | 2/s per remote | Equip, purchase, unlock, dismiss |
| `MaxInFlightPerPlayer` | 3 | Excess requests rejected |
| `ReactionLockTime` | 1.5 s | ANI-06 |
| `BaseReward` (Eager / Dramatic / Shy) | 4 / 6 / 8 coins | |
| `QualityMultiplier` (Hit / Great) | ×1 / ×1.5 | |
| `PreferenceMultiplier` (Not a fan / Okay / Favorite) | ×0.5 / ×1 / ×2 | |
| `MinReward` | 1 coin | Any rewarded hit |
| `DiscoveryBonus` | 15 coins per new pair | Up to 9 pairs in the MVP |
| Quick Toss levels, costs, and cooldown multipliers | 3 levels: 75 / 150 / 300 coins → ×0.85 / ×0.72 / ×0.6 | |
| `UnlockCost` (Shy animal) | 250 coins plus both starting Favorites discovered | |
| `FirstUnlockTarget` | 5–10 min of normal play | Pacing target to test, not a promise |
| `AutosaveInterval` | 120 s, only when changed | Check against DataStore budgets |
| `LoadRetries` | 3 with increasing backoff | |
| Splat lifetime / max splats per client | 5 s / 20 | PERF-03 |
| `PreviewMatchRate` / `MovingTargetMatchRate` | ≥95% / ≥90% | Acceptance thresholds |
| `TimeToFirstThrowTarget` | 30 s from spawn | Playtest target |

---

## 6. Architecture and the client/server boundary

### 6.1 Placement (Rojo, D-05 approved)

The Rojo layout is defined in `default.project.json` and TECHNICAL_PLAN §8, which win if this table disagrees. Synced folders: `src/shared` → `ReplicatedStorage.Shared`, `src/server` → `ServerScriptService.Server`, `src/client` → `StarterPlayer.StarterPlayerScripts.Client`. Logical areas map as follows:

| Logical area | Roblox location (proposed) | Replicated to clients? |
|---|---|---|
| Shared definitions (food profiles, animal presentation, reaction presentation map, display copies of costs and rewards, outcome and reason codes, trajectory math) | `ReplicatedStorage.Shared` (`src/shared`) | Yes. Never put anything authoritative or secret here |
| Remote definitions | `ReplicatedStorage.Shared` (one module) | Yes |
| Server-only configuration (preference tables, authoritative reward and cost values) | `ServerScriptService.Server` (`src/server`) | No |
| Server services | `ServerScriptService.Server` (`src/server`) | No |
| Client controllers | `StarterPlayer.StarterPlayerScripts.Client` (`src/client`) | Yes |
| UI | Created by client controllers; add a `StarterGui` mapping only when a task needs it | Yes |
| Habitat, enclosures, hit volumes, waypoints | `Workspace`, built in Studio and exported as `.rbxm` into the workspace, then mapped through the project file (D-27, approved 2026-12-08). Hit volumes are invisible, non-colliding with players | Yes |

### 6.2 Modules and responsibilities (`PROPOSED`)

| Module | Side | Owns | Must not |
|---|---|---|---|
| `TrajectoryMath` | Shared, pure | Arc positions over time from (origin, direction, power, food profile) | Touch instances or state |
| `FoodDefinitions` / `AnimalDefinitions` | Shared | Public, static content data | Contain preferences or authoritative rewards |
| `PreferenceConfig`, `EconomyConfig` | Server | Preferences, reward and cost values | Be replicated |
| `ThrowService` | Server | Request validation, rate limits, launch, in-flight table, stepping and resolution, result broadcast | Grant rewards directly (it calls `RewardService`) |
| `AnimalService` | Server | Spawning from definitions, waypoint movement, reaction state and lock timing | Play animations |
| `ReactionRules` | Server, pure | (outcome, quality, preference, unlocked) → (state, intensity) | Access instances |
| `RewardService` | Server, pure plus a call | Compute reward and breakdown; call `PlayerStateService` | Persist |
| `PlayerStateService` | Server | In-memory profile; the **single mutation path** (ECO-05); purchases, unlocks, discoveries; snapshots and changes sent to the owning client | Talk to DataStores (P4 delegates to `PlayerDataService`) |
| `PlayerDataService` (P4) | Server | Load, save, session lock, migration, sanitization, retries, non-saving mode | Hold gameplay rules |
| `InputController` + device adapters | Client | Mouse and touch → normalized aim (CTL-01); cancel | Decide outcomes |
| `AimPreviewController` | Client | Arc, landing marker, `Aimed-at` cosmetic | Send preview data |
| `ThrowPresenter` | Client | Predicted visual, reconciliation, impacts, fizzles | Show a reaction before the server result |
| `AnimalPresenter` | Client | Reaction state → animations and effects; smoothing | Change server state |
| `HudController`, `ShopUI`, `JournalUI`, `OnboardingController` | Client | Display server-pushed state; send requests | Hold authoritative values |

### 6.3 Throw sequence (`PROPOSED`)

1. **Client release.** Check the local cooldown and equipped food. Increment `clientSeq`. Play the animation and the predicted visual. Send `RequestThrow`.
2. **Server validation.** Run §6.6. On failure, send `ThrowRejected { clientSeq, reason }` to the thrower only.
3. **Server launch.** Compute origin, velocity, and server start time. Assign `throwId`. Store the throw in the in-flight table. Send `ThrowStarted { throwId, throwerUserId, clientSeq, foodId, origin, launchVelocity, gravity, serverStartTime }` to **all** clients.
4. **Server flight.** One server update loop advances every in-flight throw (PERF-02). The first contact or timeout produces an outcome.
5. **Server resolution.** Remove the throw from the in-flight table (ECO-03). Evaluate the reaction (ANI-05). Update the animal state. If the thrower is present, their profile is loaded, the animal is unlocked for them, and the outcome is `HIT`/`GREAT`, compute and grant the reward and any discovery.
6. **Server broadcast.** Send `ThrowResolved { throwId, outcome, animalId?, contactPoint, quality, reactionState, intensity }` to all clients. Send `RewardGranted { throwId, amount, breakdown, newBalance, discovery? }` to the thrower only.
7. **Clients.** Play the impact and reaction. The thrower shows the reward popup and the journal update.

### 6.4 Remote contract (`PROPOSED`)

| Remote | Direction | Payload | Server validation | Phase |
|---|---|---|---|---|
| `RequestThrow` | Client → server | `clientSeq` (integer), `foodId` (string), `aimDirection` (horizontal direction), `power` (number) | All of §6.6 | P1 |
| `ThrowRejected` | Server → thrower | `clientSeq`, `reason` code | — | P1 |
| `ThrowStarted` | Server → all | See §6.3 | — | P1 |
| `ThrowResolved` | Server → all | See §6.3 | — | P1 |
| `RewardGranted` | Server → thrower | See §6.3 | — | P3 |
| `RequestEquipFood` | Client → server | `foodId` | Type check, known ID, owned (P3+), rate limit, not mid-throw window | P2 |
| `RequestPurchaseUpgrade` | Client → server | `upgradeId`, `expectedLevel` | Known ID, profile loaded, level matches, below max, affordable, rate limit | P3 |
| `RequestUnlockAnimal` | Client → server | `animalId` | Known ID, profile loaded, not already unlocked, discovery requirement met, affordable, rate limit | P3 |
| `RequestDismissPrompt` | Client → server | `promptId` | Known ID, rate limit; cosmetic only, never grants anything | P3 |
| `PlayerStateUpdate` | Server → owning player | Full snapshot on load, then changes: coins, owned foods, equipped food, upgrade levels, unlocks, discoveries, onboarding flags, data state | — | P2–P4 |

Use request/response RemoteEvent pairs or client-to-server RemoteFunctions for purchases. **The server never calls a RemoteFunction on a client** (SEC-06).

### 6.5 What the client may and may not send

| The client MAY send | The client must NEVER be trusted for |
|---|---|
| Which food it wants to equip | Which animal or object was hit, contact point, or outcome |
| A horizontal aim direction and power from 0 to 1 at release | Throw origin, launch velocity or speed, angle, or flight time |
| Its own sequence number for matching visuals | Throw quality, preference, or reaction |
| Which upgrade or unlock it wants, and the level it expects | Reward amounts, coin balance, or costs |
| That it dismissed an onboarding prompt | Ownership, unlock state, upgrade levels, or discoveries |
| | Timestamps (the server uses its own clock) |

### 6.6 Server validation checklist for `RequestThrow` (`PROPOSED`, ordered cheap to expensive)

1. **Shape.** The payload has exactly the expected argument types. `clientSeq` is an integer. `foodId` is a string under a length cap. `aimDirection` is the expected vector type with finite components. `power` is a finite number. Anything else → `MALFORMED`.
2. **Rate.** The request fits the token bucket → otherwise `RATE_LIMITED`.
3. **Sequence.** `clientSeq` is greater than the last seen for this player → otherwise `DUPLICATE` (ignored).
4. **Player state.** The character exists, is alive, and has a root part → otherwise `NO_CHARACTER`.
5. **Zone.** The server-read root position is inside the throw-zone volume → otherwise `OUT_OF_ZONE`.
6. **Food.** `foodId` equals the server's recorded equipped food (and, from P3, is owned) → otherwise `FOOD_MISMATCH` or `NOT_OWNED`.
7. **Cooldown.** Server time since the player's last accepted throw is at least the effective cooldown minus `ServerTimingGrace` → otherwise `COOLDOWN`.
8. **Concurrency.** The player's in-flight throw count is below `MaxInFlightPerPlayer` → otherwise `TOO_MANY`.
9. **Normalize.** Drop the vertical part of the direction. A near-zero horizontal length → `MALFORMED`. Normalize the direction. Clamp power to [0, 1].

Rejections count per player and reason, for debugging. The MVP never kicks a player automatically (owner decision if ever needed).

### 6.7 Trajectory and hit resolution (`PROPOSED`, D-04)

- **One calculation.** `TrajectoryMath` is the only implementation of the arc. The preview, the client visual, and the server resolution all call it with the same food profile values.
- **Inputs.** Server origin, normalized horizontal direction, the food's fixed `LaunchAngle`, speed = lerp(`MinSpeed`, `MaxSpeed`, power), and gravity × `GravityScale`.
- **Stepping.** The server advances each throw in fixed sub-steps and casts from the previous point to the next using the food's `ProjectileRadius`. The query includes animal hit volumes and environment and excludes player characters and other food.
- **Contact classification.** Feed zone → `GREAT`. Body → `HIT`. Environment → `NEAR_MISS` if within `NearMissRadius` of a body volume, otherwise `MISS`.
- **No lag-compensation rewind in the MVP.** Use slow animals and generous volumes instead (ANI-08). Revisit only if the P2 evidence fails.

### 6.8 Security requirements (SEC)

**SEC-01 · Server authority**: `APPROVED` (A-05) · all phases. Hits, outcomes, rewards, currency, inventory, ownership, unlocks, discoveries, and saved progress are decided only on the server.
**SEC-02 · Narrow, validated remotes**: `APPROVED` principle (TECHNICAL_PLAN §3); details `PROPOSED` · P1. Use only the remotes in §6.4. Each handler type-checks its arguments and treats any payload as hostile.
**SEC-03 · Rate limits and server clock**: `PROPOSED` · P1. Every client-to-server remote is rate-limited per player. All timing uses the server clock.
**SEC-04 · Spoiler-sensitive data stays on the server**: `PROPOSED` · P2. Preference tables are not replicated, so data-mining the client does not reveal favorites. This protects the discovery hook. It is not a currency safeguard.
**SEC-05 · Rejections are safe and observable**: `PROPOSED` · P1. A rejected request changes no gameplay state and leaves a reason-coded server log entry or counter that tests can read.
**SEC-06 · No client trust paths**: `PROPOSED` · P1. The server never waits on a client callback. No client-to-client data is trusted. Nothing the client writes, such as attributes or values on its own character, is read as gameplay truth.

### 6.9 Performance and cleanup (PERF)

**PERF-01 · Bounded work**: `PROPOSED` · P1. In-flight throws are capped per player (§5) and therefore per server. The animal count is fixed by content.
**PERF-02 · One update loop**: `PROPOSED` · P1/P2. A single server loop steps all in-flight throws. Animal movement is driven by events and timers, not a per-animal per-frame loop.
**PERF-03 · Client effects budget**: `PROPOSED` · P1. Visual projectiles are destroyed once they resolve or time out. Splats are capped in count and lifetime. Other players' effects are reduced (MP-03).
**PERF-04 · Cleanup on leave**: `PROPOSED` · P1 (P4 with save). When a player leaves, their in-flight throws are discarded without reward, rate and cooldown state is cleared, and connections are disconnected after the final save.
**PERF-05 · Mobile performance**: `OPEN` target · P4. On the owner-chosen lowest test device, the game stays smooth with a full server throwing. The frame-rate target is chosen when that device is known.

---

## 7. Data responsibilities

### 7.1 Data ownership

| Data | Owner | Lifetime | Sent to clients? | Saved? |
|---|---|---|---|---|
| Food definitions (public fields) | Shared configuration | Static | Yes | No |
| Animal definitions (public fields), personalities | Shared configuration | Static | Yes | No |
| Preference tables | Server configuration | Static | **No** (only through results) | No |
| Reward and cost values | Server configuration (authoritative) + display copy | Static | Display copy only | No |
| Player profile (§7.2) | `PlayerStateService` → `PlayerDataService` | Session (P1–P3), persistent (P4+) | Owning player only, read-only | P4+ |
| Equipped food | `PlayerStateService` | Session (also saved in P4 as a convenience) | Owning player | Optional |
| In-flight throws | `ThrowService` | Seconds | `ThrowStarted` / `ThrowResolved` | No |
| Rate, cooldown, and sequence state | `ThrowService` | Session | No | No |
| Animal runtime state (position, reaction, lock) | `AnimalService` | Server lifetime | Yes | No |
| Preview, aim, and UI state | Client | Frame / session | — | No |
| Data state (loading, ready, non-saving) | `PlayerDataService` | Session | Owning player | No |

### 7.2 Player profile (logical shape, `PROPOSED`)

| Field | Meaning | Default for a new player |
|---|---|---|
| `SchemaVersion` | Profile format version | Current |
| `Coins` | Non-negative integer | 0 |
| `OwnedFoods` | Set of food IDs | All three MVP foods (D-10) |
| `EquippedFood` | Food ID | Standard food |
| `UpgradeLevels` | Map of upgrade ID → level | Quick Toss: 0 |
| `UnlockedAnimals` | Set of animal IDs | Eager, Dramatic |
| `Discoveries` | Map of animal ID → map of food ID → preference level discovered | Empty |
| `OnboardingFlags` | Set of completed prompt and milestone IDs | Empty |
| `Stats` | Counters, for example total feeds and first-play date, for future analytics | Zero |

This is a logical contract. The storage representation is chosen in P4.

### 7.3 Invariants the server must keep

- `Coins ≥ 0`, and only ECO-05 reason codes change it.
- `UpgradeLevels[x]` stays between 0 and its maximum. An unlocked animal is never re-locked.
- A discovery is recorded only from a server-resolved `HIT`/`GREAT` by that player.
- A profile is never written while the session is marked non-saving or before it has loaded.

---

## 8. Edge cases and expected behavior

| # | Case | Expected behavior | Requirements | Phase |
|---|---|---|---|---|
| E-01 | Payload has wrong types, NaN or infinity, huge numbers, extra fields, or missing arguments | Reject `MALFORMED`; no state change; counter increments | SEC-02, THR-04 | P1 |
| E-02 | Same `clientSeq` resent, or an older one | Ignore (`DUPLICATE`); no second throw | §6.6 | P1 |
| E-03 | Burst of requests faster than the cooldown | First accepted; the rest rejected `COOLDOWN` / `RATE_LIMITED`; client fizzles | SEC-03, THR-03 | P1 |
| E-04 | Throw while dead, respawning, or with no character | Reject `NO_CHARACTER` | §6.6 | P1 |
| E-05 | Character teleported into an enclosure or outside the habitat | Reject `OUT_OF_ZONE` | HAB-02 | P1 |
| E-06 | Food switched while the throw request is on its way | The server uses its recorded equipped food; a mismatch is rejected `FOOD_MISMATCH`; client resets | FOOD-03 | P2 |
| E-07 | The client visual landed on the animal but the server says miss (latency or movement) | The server result wins; the visual plays a miss splat at the server contact point; tracked by `MovingTargetMatchRate` | THR-09, ANI-08 | P1/P2 |
| E-08 | The server result arrives before the client's visual lands | The visual completes quickly to the contact point, then the reaction plays | THR-09 | P1 |
| E-09 | Food hits a moving animal at the flight's end, or the animal is removed mid-flight | Resolve against current server volumes; a removed animal → `MISS` | THR-06 | P2 |
| E-10 | Thrower leaves mid-flight | Reaction plays for others; no reward; throw discarded | PERF-04 | P1/P3 |
| E-11 | Two or more players' food reaches the same animal at once | Each resolves and pays independently; presentation follows priority | ANI-06, MP-04 | P2/P4 |
| E-12 | Contact with a locked animal | `Not-yet-friends`; no reward or discovery; unlock hint | PRG-05 | P3 |
| E-13 | Double-clicked purchase or unlock | `expectedLevel` / already-unlocked check; one success at most | PRG-03, PRG-04 | P3 |
| E-14 | Purchase while unaffordable or before the profile loads | Reject with reason; no deduction | PRG-03, SAVE-02 | P3/P4 |
| E-15 | Throwing before the profile loads | Allowed for fun; no reward or discovery; loading banner | SAVE-02 | P4 |
| E-16 | Load fails after retries | Non-saving session with banner; no writes | SAVE-03 | P4 |
| E-17 | Save fails | Retry, keep the changed flag, log; final attempt on leave or shutdown | SAVE-05 | P4 |
| E-18 | Quick rejoin to a different server | Session lock ensures the latest data and no overwrite | SAVE-06 | P4 |
| E-19 | Server shuts down | Attempt to save all changed profiles within the shutdown window | SAVE-04 | P4 |
| E-20 | Stored profile contains unknown IDs or out-of-range values | Keep unknown IDs, clamp values, log | SAVE-07 | P4 |
| E-21 | Profile from a newer schema version | Non-saving session; never downgrade | SAVE-07 | P4 |
| E-22 | A late joiner receives an event for an animal it hasn't loaded | Ignore safely, without errors | MP-05 | P4 |
| E-23 | Many players throwing continuously | Caps hold; one server loop; splat caps; performance is measured | PERF-01..05 | P4 |
| E-24 | Player resizes the window or rotates the device mid-aim | Aim cancels or continues cleanly; UI stays in the safe area | UI-02 | P1 |
| E-25 | The client's displayed cooldown is slightly ahead of the server's | `ServerTimingGrace` absorbs small skew; otherwise a soft fizzle | §6.6 | P1 |

---

## 9. Test and playtest plan

### 9.1 Verification approach

- **No automated checks exist yet.** Until D-20 is decided, verification is manual Studio testing plus written evidence in STATUS.md. Each handoff states exactly what was and wasn't verified (AGENTS.md).
- **Design for testability now.** `TrajectoryMath`, `ReactionRules`, the reward calculation, the validation checks, and profile migration are pure modules. They can be table-tested by a runner chosen under D-20, or by a temporary test script removed before merge.
- **Studio tools (verify that they are available in the owner's Studio version):** Play Solo; a local server with several clients (Studio Test tab) for multiplayer; the device emulator for touch layout; network latency simulation if available. **A real touch device is required for every phase gate that involves controls.** The emulator alone is not enough.
- **Exploit tests** fire remotes with crafted payloads from a client context during a Studio test session, for example a temporary test-only LocalScript. Remove test scripts before handoff, and never ship them.
- **Evidence format.** For each test, record the ID, build or date, device, steps, expected result, actual result, and pass/fail in STATUS.md or a linked test log. Add short clips or screenshots for feel and UI checks when possible.

### 9.2 Test cases

| ID | Area | Test | Pass condition | Phase |
|---|---|---|---|---|
| TST-CTL-1 | Desktop | Hold, aim, release × 20 at the near target | One request per release; preview matches outcome ≥ `PreviewMatchRate` | P1 |
| TST-CTL-2 | Touch (real device) | Same as CTL-1 with the Throw button and drag steering | Same as CTL-1; no conflict with movement or jump controls | P1 |
| TST-CTL-3 | Both | Cancel aim × 10 | Nothing sent; no cooldown starts | P1 |
| TST-CTL-4 | Both | Aim at the farthest point | Landing marker visible | P1 |
| TST-THR-1 | Resolution | Scripted identical throws at a static target | Identical outcomes | P1 |
| TST-THR-2 | Quality | Throws into feed zone, body, near ground, far ground | `GREAT` / `HIT` / `NEAR_MISS` / `MISS` as defined | P1 |
| TST-THR-3 | Latency | 200 ms simulated latency, static and moving targets | Release is instant; no reaction before server; match rates met | P1/P2 |
| TST-SEC-1 | Exploit | Malformed payloads (each case in E-01) | All rejected `MALFORMED`; no state change | P1 |
| TST-SEC-2 | Exploit | Replayed `clientSeq`; burst of 50 requests in 1 s | One throw per cooldown; duplicates ignored | P1 |
| TST-SEC-3 | Exploit | Extra fields claiming target, hit, or reward | Ignored; outcome unchanged | P1 |
| TST-SEC-4 | Exploit | Throw from outside the zone (forced teleport) | `OUT_OF_ZONE` | P1 |
| TST-SEC-5 | Exploit | Equip or throw an unowned or unknown food; buy with a wrong level, without coins, or a double purchase | All rejected; at most one deduction | P3 |
| TST-SEC-6 | Exploit | Inspect replicated containers for preference data | Not present | P2 |
| TST-ANI-1 | Reactions | Every outcome × preference combination on each animal | State matches the ANI-04 table on all clients | P2 |
| TST-ANI-2 | Content | Add a placeholder animal and food by definition only | Works without system code changes | P2 |
| TST-ECO-1 | Economy | Reward table test (ECO-02) | All values match | P3 |
| TST-ECO-2 | Economy | Misses, near misses, rejected throws, and locked-animal hits | Pay 0 | P3 |
| TST-ECO-3 | Economy | Payout log over 100 mixed throws | Each `throwId` paid at most once | P3 |
| TST-PRG-1 | Progression | Fresh player plays to the unlock | Goal visible throughout; unlock reachable; time recorded vs `FirstUnlockTarget` | P3 |
| TST-SAVE-1 | Persistence | Earn, buy, discover; leave; rejoin | All state restored | P4 |
| TST-SAVE-2 | Persistence | Simulated load failure (test hook) | Non-saving banner; stored profile unchanged after leaving | P4 |
| TST-SAVE-3 | Persistence | Simulated save failure, then recovery | Retries; no false "saved"; data written once recovered | P4 |
| TST-SAVE-4 | Persistence | Leave and quickly join a second test server | Latest data; no overwrite by the old server | P4 |
| TST-SAVE-5 | Persistence | Old-version and corrupt test profiles | Migrated or sanitized as in SAVE-07 | P4 |
| TST-MP-1 | Multiplayer | 2–4 clients throw at the same animal at once | Independent correct rewards; coherent reactions | P4 |
| TST-MP-2 | Multiplayer | Mixed desktop and real touch clients | Both see others' throws and reactions; no one can affect another's progress | P4 |
| TST-MP-3 | Multiplayer | Late joiner during active throwing | Correct current state; no errors | P4 |
| TST-PERF-1 | Performance | Full server throwing at the rate limit for 10 min on the lowest test device | No growth in active effects or in-flight entries; smooth play per PERF-05 | P4 |

### 9.3 Playtest protocol (P1, P2, P3, P5)

- **Testers:** people who have not seen the game, on both desktop and a real touch device. The count is `OPEN` (owner). At least three per device type is recommended for each gate.
- **Method:** no instructions are given. Observe and note. Ask questions only at the end.
- **Observe and record:** time to first throw (target `TimeToFirstThrowTarget`); hit rate over the first 10 throws; whether they try a second food unprompted (P2+); whether they can explain why one reward was bigger (P3+); moments of confusion or frustration; unprompted laughter or comments about animals (P2+).
- **Ask afterwards:** What was fun? What felt unfair or random? What did each animal like? What would you do next?
- **Similarity check (P2+):** ask testers to describe the game in one sentence. If descriptions center on "throw farther to collect animals", raise the ROADMAP risk.

### 9.4 Phase gate evidence

| Gate | Evidence required in STATUS.md |
|---|---|
| **P0** | Owner decisions recorded for D-01, D-02, D-03/C-03, D-05 and the D-07 prototype default (done 2026-12-08); the source-of-truth workflow documented in TECHNICAL_PLAN §8 (done); owner confirms Rojo connects to Studio (P0-T6); no untracked duplicate project |
| **P1** | TST-CTL-1..4 and TST-THR-1..3 (static) passed on desktop and a real touch device; TST-SEC-1..4 passed; playtest notes per §9.3; D-04 comparison recorded; **owner sign-off on throw feel** |
| **P2** | TST-ANI-1..2, TST-SEC-6, and TST-THR-3 (moving) passed; owner review of reactions for harmlessness (ANI-07); playtest shows the animals are distinguishable and preference matches are legible; a recorded decision to continue with the hook |
| **P3** | TST-ECO-1..3, TST-SEC-5, and TST-PRG-1 passed; first unlock reached by testers without help; confirmed free progression |
| **P4** | TST-SAVE-1..5, TST-MP-1..3, and TST-PERF-1 passed, including mobile; D-17, D-18, and D-19 decided |
| **P5** | All prior tests re-run on the release candidate; onboarding playtest passes; accessibility pass (UI-08); D-23 and D-24 done by the owner; owner acceptance. Publishing is the owner's action (A-08) |

---

## 10. Phase mapping and agent tasks

### 10.1 Requirements by phase

| Phase | Requirements first built |
|---|---|
| P0 | No implementation. Decisions D-01..D-07, C-01..C-04 |
| P1 | CTL-01..06, THR-01..10, FBK-01/02/04, FOOD-01, ANI-07 (principle), HAB-02, HAB-05, MP-02, UI-01 (partial), UI-02, SAVE-09, SEC-01..03, SEC-05..06, PERF-01..04 |
| P2 | FOOD-02, FOOD-03 (minimal), FOOD-05, ANI-01..09, FBK-05, PRG-01 (in memory), HAB-01, HAB-03, HAB-04, UI-03, UI-08 (start), SEC-04 |
| P3 | ECO-01..05, FOOD-03/04 (ownership), PRG-01 (UI)..08, FBK-03, UI-01 (complete), UI-04..06 |
| P4 | SAVE-01..08, UI-07, UI-09, MP-01, MP-03..07, ANI-06 (hardening), PERF-05 |
| P5 | Polish and tuning of all the above; UI-06/08 completion; analytics (D-23); compliance (D-24) |
| P6 | Only owner-approved items from §12 |

### 10.2 Task breakdown

"Parallel?" assumes D-05 gives a **file-based** source of truth. **If the Studio place file itself is the source of truth, all Studio edits must be done one at a time by one owner at a time.** Before starting, each task must be claimed in STATUS.md with the files it owns.

**P0: Design alignment and setup**

| Task | Output | Depends on | Parallel? |
|---|---|---|---|
| P0-T1 | Owner review of GAME_DESIGN (existing task) | — | Owner |
| P0-T2 | This spec (done; awaiting review) | — | Done |
| P0-T3 | Owner decisions on §11 items needed for P1; labels updated (done 2026-12-08 except D-05) | P0-T2 | Done |
| P0-T4 | Source-of-truth and sync decision documented in TECHNICAL_PLAN §8 + minimal Rojo project file (done 2026-12-08) | — | Done |
| P0-T5 | Test approach decision (D-20); manual verification is acceptable until decided | P0-T4 | Not blocking P1 |
| P0-T6 | Owner installs Rojo and the Studio plugin, runs `rojo serve`, connects; records the pass condition from TECHNICAL_PLAN §8.3 | P0-T4 | **Owner; blocks P1** |

**P1: Throw-feel prototype**

| Task | Output | Depends on | Parallel? |
|---|---|---|---|
| P1-T1 | Shared contracts: one food definition, `TrajectoryMath`, remote definitions, outcome and reason codes | P0 gate | **First, single owner.** Everything else uses it |
| P1-T2 | Greybox habitat + test target volumes (HAB-05) | P0 gate | Yes, with T1 (place or map files only) |
| P1-T3 | Server `ThrowService` (§6.3–6.7, SEC) | T1; T2 for testing | Yes, with T4–T6 (server files only) |
| P1-T4 | Input controller + desktop adapter + aim preview | T1 | Yes, with T3 |
| P1-T5 | Touch adapter + Throw button UI | T1; T4's adapter interface agreed | Yes, separate files |
| P1-T6 | Throw presenter: predicted visual, reconciliation, impacts, fizzles | T1 | Yes, with T3–T5 |
| P1-T7 | Exploit and validation test pass (TST-SEC-1..4) | T3 | After T3 |
| P1-T8 | D-04 physical-projectile comparison spike (not merged) | T1, T2 | Optional; isolated files |
| P1-T9 | Playtest, owner feel review, STATUS update | T3–T7 | Last |

**P2: Animal reaction vertical slice**

| Task | Output | Depends on | Parallel? |
|---|---|---|---|
| P2-T1 | Content definitions: 3 foods, 3 animals, personalities; server-only preference configuration | P1 gate; D-09..D-12 | **Single owner of configuration** |
| P2-T2 | `AnimalService`: spawning, waypoint movement, reaction state and locks | T1 schema | Yes, with T3–T5 |
| P2-T3 | `ReactionRules` pure module + its table test | T1 schema | Yes |
| P2-T4 | `AnimalPresenter`: state → animation and effects | T6 asset contract | Yes |
| P2-T5 | Minimal food selector (C-02) + equip remote | T1 | Yes |
| P2-T6 | Asset task: animal models and animations. Contract: rig type, named animation for each ANI-04 state, hit-volume sizes, scale. Food models and icons | D-12; contract agreed with the T4 owner | Yes, with code (assets only) |
| P2-T7 | Discovery tracking in memory + discovery feedback | T3 | After T3 |
| P2-T8 | Habitat layout to HAB-01/03/04 | P1-T2, D-12 | Yes (place or map only) |
| P2-T9 | Tests TST-ANI-*, playtest, owner reaction review | All | Last |

**P3: Reward and unlock progression**

| Task | Output | Depends on | Parallel? |
|---|---|---|---|
| P3-T1 | `PlayerStateService` in memory with the single mutation path | P2 gate; C-01 | **First, single owner** |
| P3-T2 | Reward calculation + integration into resolution + `RewardGranted` | T1 | After T1 |
| P3-T3 | Quick Toss + purchase flow | T1; D-13 | Yes, with T4 (separate handlers) |
| P3-T4 | Animal unlock + locked-animal evaluation | T1; D-14, D-15 | Yes, with T3 |
| P3-T5 | HUD coins, reward breakdown popup, next goal | T2 contract | Yes (UI files) |
| P3-T6 | Shop panel | T3/T4 contracts | Yes (UI files) |
| P3-T7 | Journal UI | P2-T7 contract | Yes (UI files) |
| P3-T8 | Onboarding prompts (UI-06) | T5 | After T5 |
| P3-T9 | Economy and exploit tests, pacing playtest, tuning | All | Last |

**P4: Persistence and multiplayer hardening**

| Task | Output | Depends on | Parallel? |
|---|---|---|---|
| P4-T1 | `PlayerDataService`: load, save, versioning, migration, sanitization | P3 gate; D-17, D-18 | Single owner |
| P4-T2 | Session lock, rejoin, shutdown saving | T1 | Same owner as T1 (same module) |
| P4-T3 | Data-state UI (UI-09) + onboarding persistence | T1 contract | Yes (UI files) |
| P4-T4 | Multiplayer hardening (MP-*, ANI-06) | P3 gate | Yes, with T1 (gameplay files) |
| P4-T5 | Performance and cleanup review (PERF-*) on the lowest test device | T4 | After T4 |
| P4-T6 | TST-SAVE-*, TST-MP-*, TST-PERF-1 | All | Last |

**P5** tasks are defined when P4 closes: content completion, audio and visual polish, accessibility, analytics (D-23), compliance (D-24), and the release checklist. **P6** tasks need individual owner approval.

### 10.3 Parallel-work rules (in addition to ROADMAP)

- Shared contracts (P1-T1, P2-T1, P3-T1) are single-owner tasks and come first. Changing a contract later needs the agreement of every agent that depends on it, recorded in STATUS.md.
- Server and client files can be split between agents. One module or one UI screen is never split between agents.
- An asset task runs in parallel only against a written asset contract (P2-T6).
- No agent edits STATUS.md claims belonging to another agent.

---

## 11. Open decisions

D-01..D-06 are owned by GAME_DESIGN §7 and summarized here. D-07 onward are new in this spec. "Placeholder OK" means agents may build the recommended default reversibly before the owner decides.

| ID | Decision | Recommended default | Trade-offs | Needed by | Placeholder OK? |
|---|---|---|---|---|---|
| D-01 | Main differentiator | **APPROVED 2026-12-08.** Personalities and preferences + skillful throws (§2.1) | Distinctive but needs good reactions and art; untested | P0 gate | — |
| D-02 | MVP scope | **APPROVED 2026-12-08** at GAME_DESIGN §5 level (§2.2) | Small and testable; fewer collection hooks than competitors | P0 gate | — |
| D-03 | Audience and device priority | **APPROVED 2026-12-08.** Casual and family-friendly; touch and desktop parity (C-03 resolved) | Parity costs more P1 time but avoids rework | P0 gate | — |
| D-04 | Throw physics approach | Simulated server arc; spike a physical projectile | Simulated: consistent and cheap; physical: may feel livelier but harder to validate | P1 gate | Yes |
| D-05 | Source-of-truth and sync workflow | **APPROVED 2026-12-08: Rojo**; the workspace is the source of truth for code (TECHNICAL_PLAN §8) | — | Before any code | — |
| D-06 | Multiplayer shape | Small shared habitat after P3; no PvP | Social life vs extra hardening work | P4 start | Yes |
| D-07 | Aim control scheme | **Prototype default APPROVED 2026-12-08:** hold-and-release with back-and-forth power and landing marker; compare drag-to-aim in P1. Final choice still open | Timing adds skill but can frustrate; drag is precise but collides with camera drag on touch | P1 start (default), P1 gate (final) | Yes |
| D-08 | Food ownership model | Owned foods are unlimited; no consumables | Simpler and fairer; loses a coin sink and the "buy food" loop (which mirrors the competitor) | P3 start | Yes |
| D-09 | MVP animal count | 3 total; the third is the unlock (C-04) | Less art; only one unlockable animal | P2 start | Yes |
| D-10 | Starting foods | All 3 owned at start | Discovery starts at once; no food unlock progression | P2 start | Yes |
| D-11 | Preference model | Favorite / Okay / Not a fan; one Favorite per animal and per food; Not a fan pays ×0.5 | Readable and fair; less nuance than more levels | P2 start | Yes |
| D-12 | Species, food items, names, art style, habitat theme | Greybox placeholders until chosen; archetypes per ANI-02 | Owner taste and asset availability decide; unverified asset sources must not be assumed | P2-T6 start | Greybox only |
| D-13 | Throw upgrade | Quick Toss (cooldown, 3 levels) | Useful without trivializing skill; less dramatic than a range or power upgrade | P3 start | Yes |
| D-14 | Animal unlock condition | Discover both starting Favorites + 250 coins | Reinforces the hook; two conditions are slightly more complex to explain | P3 start | Yes |
| D-15 | Locked animal in a shared server | Visible to all; `Not-yet-friends` for locked players | Builds desire; may confuse players without a clear hint | P3 start | Yes |
| D-16 | Satiety or anti-farming | None in the MVP; revisit if playtests show single-animal farming | Simpler; possible repetitive optimal play | P3 tuning | Yes |
| D-17 | Load-failure policy | Non-saving session with banner (SAVE-03) | Player keeps playing but may lose that session; kicking is clearer but harsher | P4 start | No |
| D-18 | Persistence implementation | Decide at P4 start: in-house wrapper over DataStores with a session lock vs a vetted community library (for example ProfileStore; license and maintenance **unverified**) | Library: proven locking, but a dependency; in-house: full control, more risk | P4 start | No |
| D-19 | Max players per server | Small; set from TST-PERF-1 | Livelier vs readability and performance | P4 | No |
| D-20 | Automated test tooling | Pure modules now; choose a runner after D-05 (dependency and license review per TECHNICAL_PLAN §1) | Faster regression checks vs added tooling | P1 start | Manual only until decided |
| D-21 | Aim assist / slower charge option | Tuning hook in P1; decide the default from the P1 playtest; player toggle in P5 | Accessibility vs skill expression | P1 gate | Yes |
| D-22 | Gamepad/console support | Not in the MVP | Reach vs testing cost | Before P5 platform settings | N/A |
| D-23 | Analytics scope and tool | Roblox's built-in analytics only (verify current features); funnel: join → first throw → first hit → first discovery → first unlock | Evidence vs privacy and scope; external tools need owner approval | P5 start | No |
| D-24 | Maturity/age guidance and platform compliance | Owner completes Roblox's required experience questionnaires and guideline review (verify current requirements) | Required before release; owner action | P5 gate | No |
| D-25 | Throw origin rule | Throw from anywhere in the viewing area | Freedom vs fixed spots that would simplify validation and readability | P1 start | Yes |
| ~~D-27~~ | How world geometry and models are tracked under Rojo | **APPROVED 2026-12-08:** build in Studio, export the result as `.rbxm` into the workspace, map it through the project file (TECHNICAL_PLAN §8.2) | — | P1-T2 start | — |
| ~~D-28~~ | Version control | **APPROVED 2026-12-08:** initialize git now; the current workspace state is the first commit | — | P1 start | — |
| D-26 | Preference hints | None in P2; consider soft hints in P5 if testers get stuck | Discovery stays meaningful vs some players stalling | P5 | Yes |
| Testers | Playtest tester count and recruitment | At least three per device type per gate | Evidence quality vs effort | P1 gate | — |

---

## 12. Deferred systems register (`DEFERRED`)

Each item below needs an approved design, a success measure, a test plan, and compatible server and data changes before work begins (ROADMAP P6). Defaults: **no daily streak pressure, trading, rebirth, paid power, or randomized paid rewards** (ROADMAP P6).

Monetization (cosmetics only, if ever approved; receipts must be processed idempotently per TECHNICAL_PLAN §7) · More animals, foods, or habitats · Achievements · Leaderboards · Limited events · Social features (gifting, co-op feeding goals) · Rare or randomized rewards · Gamepad/console tuning · Lag-compensation rewind · Animal pathfinding or following behaviors.

---

## 13. Sources and verification notes

- **Internal:** AGENTS.md, README.md, GAME_DESIGN.md, ROADMAP.md, TECHNICAL_PLAN.md, STATUS.md (all read on 2026-12-08).
- **Competitor:** the [Throw Food For Animals Roblox listing](https://www.roblox.com/games/120219252362013/Throw-Food-For-Animals), as summarized in GAME_DESIGN §2. It was **not re-checked** for this spec.
- **No new external research was done for this spec.** It contains no market metrics, demographics, or asset availability claims.
- **Roblox platform behavior** mentioned here is from general knowledge and is **unverified against current documentation**. Verify before relying on it: default camera use of the secondary mouse button, client-influenced character position, DataStore request budgets and Studio API access, session-locking patterns, Studio multi-client testing, the device emulator and latency simulation, StreamingEnabled event behavior, built-in analytics features, and required experience questionnaires. Record verified facts and their sources in TECHNICAL_PLAN.md when an implementation task depends on them.
- **All numbers in §5** are proposed starting values, not data.

---

## 14. Change log

| Date | Change | By |
|---|---|---|
| 2026-12-08 | Initial draft (P0-T2) | Planning agent |
| 2026-12-08 | Recorded owner approval of D-01, D-02, D-03 (resolves C-03) and the D-07 prototype default (P0-T3) | Planning agent for owner |
| 2026-12-08 | D-05 approved (Rojo); §1.2, §6.1, §9.4, §10.2, §11 updated; D-27 and D-28 added (P0-T4) | Planning agent for owner |
| 2026-12-08 | Owner decisions: D-27 and D-28 approved; Standard `MinSpeed`/`MaxSpeed`/`ProjectileRadius` added to §5 as approved P1 placeholders; greybox target distance constraint added to HAB-05; runtime remotes stay in `ReplicatedStorage.Remotes` (P1-T1 result, P1-T3) | Agent for owner |
